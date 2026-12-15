import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/display_limits.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';
import 'package:date_resolver/zone3/plan_list.dart';

/// Counts export calls; items named `bad*` fail, others succeed.
class FakeBridge extends BridgeClient {
  final StreamController<ExportProgress> _progress =
      StreamController<ExportProgress>.broadcast();
  int exportCalls = 0;
  int openGalleryCalls = 0;

  @override
  Stream<ExportProgress> get onExportProgress => _progress.stream;

  @override
  Future<void> openGallery() async {
    openGalleryCalls++;
  }

  @override
  Future<ExportResult> exportItems({
    required String targetFolderName,
    required List<ExportItemRequest> items,
  }) async {
    exportCalls++;
    final logs = <ExportFileLog>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final bad = item.originalName.startsWith('bad');
      logs.add(
        ExportFileLog(
          originalName: item.originalName,
          targetName: item.targetName,
          status: bad ? 'failed' : 'success',
          errorCode: bad ? 'ERR_DECODE_FAILED' : null,
          reason: bad ? 'Failed to decode image bytes' : null,
        ),
      );
      _progress.add(ExportProgress(current: i + 1, total: items.length));
    }
    return ExportResult(
      succeededCount: logs.where((l) => l.status == 'success').length,
      warningCount: 0,
      failedCount: logs.where((l) => l.status != 'success').length,
      fileLogs: logs,
    );
  }
}

List<DryRunItem> _plan() => const [
  DryRunItem(
    incomingOrder: 0,
    uriString: 'content://secret/1',
    originalName: 'a.png',
    targetName: 'a.jpg',
    originalTimeSec: 1700000000,
    assignedTimeSec: 1700000000,
    warningBadges: [WarningBadge.stepOffset, WarningBadge.webpToJpg],
  ),
  DryRunItem(
    incomingOrder: 1,
    uriString: 'content://secret/2',
    originalName: 'bad.png',
    targetName: 'bad.jpg',
    originalTimeSec: 1700000000,
    assignedTimeSec: 1700000001,
    warningBadges: [WarningBadge.collisionRename],
  ),
];

/// Deliberately reversed: PlanListView must join by incomingOrder, not position.
List<ResolvedMediaItem> _resolvedItems() => [
  _resolved(1, 'bad.png', 1794903957, 1000102199, 'PNG', true),
  _resolved(0, 'a.png', 1796054643, 1000102232, 'WEBP', false),
];

ResolvedMediaItem _resolved(int o, String n, int m, int id, String f, bool a) =>
    ResolvedMediaItem(
      incomingOrder: o,
      uriString: 'content://secret/${o + 1}',
      originalName: n,
      dateModifiedSec: m,
      mediaStoreId: id,
      realFormatHint: f,
      isAnimated: a,
    );

void main() {
  testWidgets('Dry Run writes nothing; Approve exports once; Audit counts', (
    WidgetTester tester,
  ) async {
    // Tall surface: refined cards (tap hint row) are taller, so both cards
    // must be built/visible without scrolling the lazy list.
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fake = FakeBridge();
    bool? dryRunResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                dryRunResult = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => DryRunScreen(
                      plan: _plan(),
                      settings: const TimelineSettings(),
                      resolvedItems: _resolvedItems(),
                      targetFolderName: 'DateResolver',
                      bridge: fake,
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Dry Run Preview'), findsOneWidget);
    // Phase A cards: big number = final position; share order small;
    // MediaStore ID + detected format joined by incomingOrder (reversed
    // fixture above proves the join is not positional).
    expect(
      find.textContaining('#1 · FileName', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('#2 · FileName', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('FileName: a.png', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('FileName: bad.png', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Detected: WEBP → Output: JPG'), findsOneWidget);
    expect(find.text('Detected: PNG → Output: JPG'), findsOneWidget);
    expect(find.text('1000102232'), findsOneWidget);
    expect(find.text('1000102199'), findsOneWidget);
    expect(find.text('Share order'), findsNWidgets(2));
    // Redesigned card (owner 2026-12-15): "Original time" row on the card;
    // honest "Source (MediaStore)" label lives in the inspect sheet only.
    // Per-card tap hint is gone — one top subtitle hint replaces it.
    expect(find.text('Original time'), findsNWidgets(2));
    expect(find.text('Resolved time'), findsNWidgets(2));
    expect(find.text('Source (MediaStore)'), findsNothing);
    expect(find.text('Tap card for raw fields'), findsNothing);
    expect(find.text('Tap any card for raw fields'), findsOneWidget);
    expect(find.text('Output file'), findsNWidgets(2));
    expect(find.text('a.jpg'), findsOneWidget);
    expect(find.text('bad.jpg'), findsOneWidget);
    // Readable dates with seconds on Original/Resolved/Date modified rows.
    expect(
      find.textContaining(RegExp(r'· \d{2}:\d{2}:\d{2} [AP]M')),
      findsNWidgets(6),
    );
    // Adjustment pill only when assigned != original (item 1 is +1s).
    expect(find.text('+1s'), findsOneWidget);
    // Old raw tracking line / animated noise is gone from the cards.
    expect(find.textContaining('animated:'), findsNothing);
    expect(find.textContaining('dateModifiedSec:'), findsNothing);
    expect(find.text('WEBP → JPG'), findsNothing);
    expect(find.textContaining('+1s Step'), findsOneWidget);
    expect(find.textContaining('Collision Rename'), findsOneWidget);
    expect(
      find.text('No files have been written yet. Originals are read-only.'),
      findsOneWidget,
    );
    expect(find.textContaining('content://'), findsNothing);
    expect(fake.exportCalls, 0);

    // Tap-to-inspect: tapping card #1 opens the raw-fields bottom sheet
    // (real V1 fields only — raw DATE_MODIFIED sec, format, animated flag,
    // full names; never a URI). Tapping Close returns to the preview.
    await tester.tap(
      find.textContaining('FileName: a.png', findRichText: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Raw fields'), findsOneWidget);
    expect(find.text('DATE_MODIFIED (sec)'), findsOneWidget);
    expect(find.text('1796054643'), findsOneWidget);
    expect(find.text('WEBP'), findsOneWidget);
    expect(find.text('Animated'), findsOneWidget);
    expect(find.text('false'), findsOneWidget);
    expect(
      find.text('a.jpg'),
      findsNWidgets(2),
    ); // card (truncated) + sheet (full)
    expect(find.textContaining('Zone 2 returns MediaStore'), findsOneWidget);
    expect(find.textContaining('content://'), findsNothing);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Raw fields'), findsNothing);

    await tester.tap(find.text('Back / Edit'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(dryRunResult, isFalse);
    expect(fake.exportCalls, 0);

    // Approve: exactly one export, Audit shows exact counts.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(fake.exportCalls, 1);
    expect(find.text('Export Audit'), findsOneWidget);
    // Owner redesign 2026-12-15: summary card + compact result cards.
    // V2.4 Option 2: header must be truthful (1 succeeded, 1 failed).
    expect(find.text('1 of 2 Files Exported (1 Failed)'), findsOneWidget);
    expect(find.text('Pictures/DateResolver/'), findsOneWidget);
    expect(find.text('1 Succeeded'), findsOneWidget);
    expect(find.text('0 Warnings'), findsOneWidget);
    expect(find.text('1 Failed'), findsOneWidget);
    // Plain #n like Dry Run/Home (owner 2026-12-15: no #001 padding).
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('#001'), findsNothing);
    expect(find.text('a.jpg'), findsOneWidget);
    expect(find.text('bad.jpg'), findsOneWidget);
    // 3-line cards: From filename alone on line 2 (no date squeezed on)...
    expect(find.text('From: a.png'), findsOneWidget);
    expect(find.text('From: bad.png'), findsOneWidget);
    expect(find.textContaining('From: bad.png •'), findsNothing);
    // ...full resolved timestamp on its own line 3, one per card.
    expect(
      find.textContaining(RegExp(r'· \d{2}:\d{2}:\d{2} [AP]M')),
      findsNWidgets(2),
    );
    // Shift pill only when assigned != original (bad item is +1s).
    expect(find.text('+1s'), findsOneWidget);
    // Failed reason stays visible; no Success text / Copy Log button.
    expect(find.textContaining('ERR_DECODE_FAILED'), findsOneWidget);
    expect(find.textContaining('Success'), findsNothing);
    expect(find.text('Copy Log'), findsNothing);

    // Open Gallery fires the bridge once and stays on Audit (no pop).
    expect(find.text('Open Gallery'), findsOneWidget);
    await tester.tap(find.text('Open Gallery'));
    await tester.pumpAndSettle();
    expect(fake.openGalleryCalls, 1);
    expect(find.text('Export Audit'), findsOneWidget);
    expect(find.text('open'), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(dryRunResult, isTrue);
    expect(fake.exportCalls, 1);
  });

  testWidgets('cards fit 360dp width without overflow (no date wrapping)', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PlanListView(plan: _plan(), resolvedItems: _resolvedItems()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.textContaining('#1 · FileName', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Original time'), findsNWidgets(2));
    expect(find.text('Tap card for raw fields'), findsNothing);
  });

  // Owner fix 2026-12-15: Audit follows Filename shown (preset 10 here)
  // on both name lines, and the Preview files limiter stays OFF in
  // Audit — all 3 files listed although the preview showed only 1.
  testWidgets('Audit @360dp: Filename 10 honoured, Preview limit OFF', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const stems = [
      'd701648c36a1b2c3d4e5f60718293a4b',
      'a8823787aab1c2d3e4f5061728394a5b6',
      'f48f0793aab1c2d3e4f5061728394a5b6',
    ];
    final plan = [
      for (var i = 0; i < stems.length; i++)
        DryRunItem(
          incomingOrder: i,
          uriString: 'content://secret/${i + 1}',
          originalName: '${stems[i]}.png',
          targetName: '${stems[i]}.jpg',
          originalTimeSec: 1700000000 + i,
          assignedTimeSec: 1700000000 + i + (i == 0 ? 96 : 0),
          warningBadges: const [],
        ),
    ];
    final fake = FakeBridge();
    await tester.pumpWidget(
      MaterialApp(
        home: DryRunScreen(
          plan: plan,
          settings: const TimelineSettings(),
          targetFolderName: 'DateResolver',
          bridge: fake,
          displayLimits: const DisplayLimits(
            filenameLimit: 10,
            previewLimit: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Showing 1 of 3 files · Tap any card for raw fields'),
      findsOneWidget,
    );
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(fake.exportCalls, 1);
    expect(find.text('Export Audit'), findsOneWidget);
    for (final stem in stems) {
      final head = stem.substring(0, 10);
      expect(find.text('$head...jpg'), findsOneWidget);
      expect(find.text('From: $head...png'), findsOneWidget);
    }
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('#3'), findsOneWidget);
    expect(find.text('+1m 36s'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
