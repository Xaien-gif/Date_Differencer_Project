import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';

/// Counts export calls; items named `bad*` fail, others succeed.
class FakeBridge extends BridgeClient {
  final StreamController<ExportProgress> _progress =
      StreamController<ExportProgress>.broadcast();
  int exportCalls = 0;

  @override
  Stream<ExportProgress> get onExportProgress => _progress.stream;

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
    expect(find.text('1. a.jpg'), findsOneWidget);
    expect(find.text('2. bad.jpg'), findsOneWidget);
    const d0 =
        '#0 | dateModifiedSec: 1796054643 | id: 1000102232 | format: WEBP | animated: false';
    const d1 =
        '#1 | dateModifiedSec: 1794903957 | id: 1000102199 | format: PNG | animated: true';
    expect(find.text(d0), findsOneWidget);
    expect(find.text(d1), findsOneWidget);
    expect(find.textContaining('+1s Step'), findsOneWidget);
    expect(find.textContaining('Collision Rename'), findsOneWidget);
    // `.png`-named WEBP bytes are labelled actual WEBP so `.png -> .jpg`
    // does not look like an extension mismatch; plain names stay plain.
    expect(find.text('From: a.png (actual: WEBP)'), findsOneWidget);
    expect(find.text('From: bad.png'), findsOneWidget);
    expect(
      find.text('No files have been written yet. Originals are read-only.'),
      findsOneWidget,
    );
    expect(find.textContaining('content://'), findsNothing);
    expect(fake.exportCalls, 0);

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
    expect(find.text('Export complete: 2/2'), findsOneWidget);
    expect(find.text('Succeeded: 1'), findsOneWidget);
    expect(find.text('Warnings: 0'), findsOneWidget);
    expect(find.text('Failed: 1'), findsOneWidget);
    expect(find.textContaining('ERR_DECODE_FAILED'), findsOneWidget);
    // Owner asked for no Copy Log button on Audit.
    expect(find.text('Copy Log'), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(dryRunResult, isTrue);
    expect(fake.exportCalls, 1);
  });
}
