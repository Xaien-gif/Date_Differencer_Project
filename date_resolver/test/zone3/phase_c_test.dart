import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/display_limit_controls.dart';
import 'package:date_resolver/zone3/display_limits.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';
import 'package:date_resolver/zone3/plan_list.dart';

class _FakeBridge extends BridgeClient {
  int exported = 0;
  @override
  Stream<ExportProgress> get onExportProgress => const Stream.empty();
  @override
  Future<ExportResult> exportItems({
    required String targetFolderName,
    required List<ExportItemRequest> items,
  }) async {
    exported = items.length;
    return ExportResult(
      succeededCount: items.length,
      warningCount: 0,
      failedCount: 0,
      fileLogs: [
        for (final item in items)
          ExportFileLog(
            originalName: item.originalName,
            targetName: item.targetName,
            status: 'success',
          ),
      ],
    );
  }
}

List<DryRunItem> _longPlan(int n) => [
  for (var i = 0; i < n; i++)
    DryRunItem(
      incomingOrder: i,
      uriString: 'content://secret/$i',
      originalName: 'abcdefghijklmnopqrst$i.png',
      targetName: 'abcdefghijklmnopqrst$i.jpg',
      originalTimeSec: 1700000000 + i,
      assignedTimeSec: 1700000000 + i,
      warningBadges: const [],
    ),
];

/// Long 32-char stems for Audit filename-limit tests. Item 1 shifts
/// +96s so the green pill reads `+1m 36s`.
const _auditStems = [
  'd701648c36a1b2c3d4e5f60718293a4b',
  'a8823787aab1c2d3e4f5061728394a5b6',
  'f48f0793aab1c2d3e4f5061728394a5b6',
];

List<DryRunItem> _auditPlan() => [
  for (var i = 0; i < _auditStems.length; i++)
    DryRunItem(
      incomingOrder: i,
      uriString: 'content://secret/$i',
      originalName: '${_auditStems[i]}.png',
      targetName: '${_auditStems[i]}.jpg',
      originalTimeSec: 1700000000 + i,
      assignedTimeSec: 1700000000 + i + (i == 0 ? 96 : 0),
      warningBadges: const [],
    ),
];

class _ControlsHarness extends StatefulWidget {
  const _ControlsHarness();
  @override
  State<_ControlsHarness> createState() => _ControlsHarnessState();
}

class _ControlsHarnessState extends State<_ControlsHarness> {
  DisplayLimits limits = const DisplayLimits();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: DisplayLimitControls(
        limits: limits,
        onChanged: (l) => setState(() => limits = l),
      ),
    ),
  );
}

void main() {
  test('limitFilename: full, presets, manual, short names', () {
    const long = 'abcdefghijklmnopqrst.png'; // 26 chars
    expect(limitFilename(long, null), long); // Full = complete, untruncated
    expect(limitFilename('short.png', null), 'short.png');
    // Stem-only rule (owner fix 2026-12-15): limit counts stem chars,
    // full extension always kept intact.
    expect(limitFilename(long, 10), 'abcdefghij...png');
    expect(limitFilename(long, 5), 'abcde...png');
    expect(limitFilename(long, 2), 'ab...png');
    expect(limitFilename('f48f0793abc.png', 7), 'f48f079...png');
    expect(limitFilename('f48f0793abc.jpg', 7), 'f48f079...jpg');
    expect(limitFilename('a.png', 7), 'a.png'); // short stem: no '...'
    expect(limitFilename(long, 26), long);
    expect(limitFilename(long, 100), long);
  });

  test('visiblePlanCount + showingText', () {
    expect(visiblePlanCount(150, null), 150);
    expect(visiblePlanCount(150, 15), 15);
    expect(visiblePlanCount(3, 15), 3);
    expect(showingText(150, 15), 'Showing 15 of 150 files');
    expect(showingText(3, 15), isNull);
    expect(showingText(3, null), isNull);
    expect(
      previewHintText(150, 15),
      'Showing 15 of 150 files · Tap any card for raw fields',
    );
    expect(previewHintText(3, null), 'Tap any card for raw fields');
  });

  testWidgets('PlanListView honours preview + filename limits', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlanListView(
            plan: _longPlan(3),
            displayLimits: const DisplayLimits(
              filenameLimit: 7,
              previewLimit: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tap card for raw fields'), findsNothing);
    expect(
      find.textContaining('FileName: abcdefg...png', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('abcdefghijklmnopqrst'), findsNothing);
  });

  testWidgets('Dry Run shows Showing text; Approve exports ALL files', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fake = _FakeBridge();
    await tester.pumpWidget(
      MaterialApp(
        home: DryRunScreen(
          plan: _longPlan(2),
          settings: const TimelineSettings(),
          targetFolderName: 'DateResolver',
          bridge: fake,
          displayLimits: const DisplayLimits(previewLimit: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Showing 1 of 2 files · Tap any card for raw fields'),
      findsOneWidget,
    );
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(fake.exported, 2); // display limit never limits export
  });

  testWidgets('redesigned card: 360dp, long date + +10m never overflows', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final original =
        DateTime(2026, 9, 30, 12, 59, 59).millisecondsSinceEpoch ~/ 1000;
    final item = DryRunItem(
      incomingOrder: 3,
      uriString: 'content://secret/x',
      originalName: 'f48f0793abc123.png',
      targetName: 'f48f0793abc123.jpg',
      originalTimeSec: original,
      assignedTimeSec: original + 600,
      warningBadges: const [WarningBadge.stepOffset],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DryRunScreen(
          plan: [item],
          settings: const TimelineSettings(stepOffsetSec: 600),
          targetFolderName: 'DateResolver',
          bridge: _FakeBridge(),
          displayLimits: const DisplayLimits(filenameLimit: 7),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // New layout landmarks: stem-limited name w/ intact extension,
    // Original/Resolved rows, 2-column grid labels, no per-card hint.
    expect(
      find.textContaining('FileName: f48f079...png', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Original time'), findsOneWidget);
    expect(find.text('Resolved time'), findsOneWidget);
    expect(find.text('Date modified'), findsOneWidget);
    expect(find.text('Source MediaStore ID'), findsOneWidget);
    expect(find.text('Share order'), findsOneWidget);
    expect(find.text('Output file'), findsOneWidget);
    expect(find.text('f48f079...jpg'), findsOneWidget);
    expect(find.text('Tap card for raw fields'), findsNothing);
    expect(find.text('Tap any card for raw fields'), findsOneWidget);
    // Full long timestamp present as an uncut string + pill rendered.
    expect(find.textContaining('Sep 30, 2026 · 12:59:59 PM'), findsWidgets);
    expect(find.text('+10m'), findsOneWidget);
  });

  // Owner fix 2026-12-15: Export Audit must follow the Filename shown
  // setting (same limitFilename as Home/Dry Run) and must IGNORE the
  // Preview files limiter — every exported file is always listed.
  testWidgets('Audit preset 10 @360dp: limited names, all files listed', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fake = _FakeBridge();
    await tester.pumpWidget(
      MaterialApp(
        home: DryRunScreen(
          plan: _auditPlan(),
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
    expect(fake.exported, 3);
    expect(find.text('Export Audit'), findsOneWidget);
    // 10 stem chars + ... + intact extension, on BOTH lines, all 3 files
    // even though Preview files was limited to 1.
    for (final stem in _auditStems) {
      final head = stem.substring(0, 10);
      expect(find.text('$head...jpg'), findsOneWidget);
      expect(find.text('From: $head...png'), findsOneWidget);
    }
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('#3'), findsOneWidget);
    // Old middle-chop (8 ... tail) must be gone from Audit.
    expect(find.textContaining('d701648c...18293a4b.jpg'), findsNothing);
    expect(find.text('+1m 36s'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Audit Full @360dp: long name wraps, +1m 36s pill pinned', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: DryRunScreen(
          plan: _auditPlan(),
          settings: const TimelineSettings(),
          targetFolderName: 'DateResolver',
          bridge: _FakeBridge(),
          displayLimits: const DisplayLimits(), // Full: filenameLimit null
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(find.text('Export Audit'), findsOneWidget);
    // Complete untruncated names: Full data is the long name with
    // zero-width spaces between stem chars only (breakableFilename) —
    // the `.jpg`/`.png` extension stays contiguous, never split.
    String breakable(String stem, String ext) =>
        '${stem.split('').join('\u200B')}$ext';
    final nameFinder = find.text(breakable(_auditStems[0], '.jpg'));
    expect(nameFinder, findsOneWidget);
    expect(
      find.text('From: ${breakable(_auditStems[0], '.png')}'),
      findsOneWidget,
    );
    // Wraps onto 2 lines at 360dp (taller than one 15sp line) and the
    // name stays inside the screen.
    final nameRect = tester.getRect(nameFinder);
    expect(nameRect.height, greaterThan(30));
    expect(nameRect.right, lessThanOrEqualTo(360));
    // Green +1m 36s pill: visible, pinned inside the card's right edge
    // on the name's first line — not pushed off or clipped.
    final pillFinder = find.text('+1m 36s');
    expect(pillFinder, findsOneWidget);
    final pillRect = tester.getRect(pillFinder);
    expect(pillRect.right, lessThanOrEqualTo(360 - 16 - 12));
    expect(pillRect.left, greaterThan(nameRect.left));
    expect(pillRect.top, lessThan(nameRect.top + 5));
    expect(tester.takeException(), isNull);
  });

  // V4.1: limiter chips became sliders; customs apply via the same
  // dialog and land on the live value badge ('12 chars' / '12 files').
  testWidgets('controls: custom dialogs set slider badges', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: _ControlsHarness()));
    await tester.pumpAndSettle();
    expect(find.text('Display Limiters'), findsOneWidget);
    expect(find.text('Control what to show in previews.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('name-limit-custom')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('custom-limit-field')),
      '12',
    );
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('12 chars'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('preview-limit-custom')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('custom-limit-field')),
      '12',
    );
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('12 files'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
