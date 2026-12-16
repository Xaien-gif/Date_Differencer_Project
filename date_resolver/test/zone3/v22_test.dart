// test/zone3/v22_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_calculator.dart';
import 'package:date_resolver/zone3/timeline_preset_controls.dart';

class _Captured {
  int? step;
  int? pause;
  int? gap;
}

class _ControlsHarness extends StatefulWidget {
  final _Captured captured;
  const _ControlsHarness(this.captured);
  @override
  State<_ControlsHarness> createState() => _ControlsHarnessState();
}

class _ControlsHarnessState extends State<_ControlsHarness> {
  int _step = 2, _pause = 20, _gap = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: TimelinePresetControls(
      stepSec: _step,
      pauseSec: _pause,
      gapSec: _gap,
      onStep: (v) {
        widget.captured.step = v;
        setState(() => _step = v);
      },
      onPause: (v) {
        widget.captured.pause = v;
        setState(() => _pause = v);
      },
      onGap: (v) {
        widget.captured.gap = v;
        setState(() => _gap = v);
      },
    ),
  );
}

Future<_Captured> _pumpControls(WidgetTester tester) async {
  final captured = _Captured();
  await tester.pumpWidget(MaterialApp(home: _ControlsHarness(captured)));
  return captured;
}

Future<void> _openCustom(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(ValueKey('preset-custom-$label')));
  await tester.pumpAndSettle();
}

Future<void> _enterAndApply(WidgetTester tester, String text) async {
  await tester.enterText(
    find.byKey(const ValueKey('custom-timing-field')),
    text,
  );
  await tester.tap(find.text('Apply'));
  await tester.pumpAndSettle();
}

MediaItemInput _clue(int order, int sec) => MediaItemInput(
  incomingOrder: order,
  uriString: 'content://media/$order',
  originalName: 'img$order.jpg',
  dateModifiedSec: sec,
);

void main() {
  test('Zone 1 math is unchanged for custom values (step 45s)', () {
    const base = 10800;
    final result = TimelineCalculator.calculate(
      [_clue(0, base), _clue(1, base), _clue(2, base)],
      settings: const TimelineSettings(
        stepOffsetSec: 45,
        sessionPauseThresholdSec: 90,
        batchGapSec: 240,
      ),
    );
    expect(result.map((e) => e.assignedTimeSec), [base, base + 45, base + 90]);
    expect(result[1].warningBadges, [WarningBadge.stepOffset]);
  });

  testWidgets('custom Step (seconds) and Gap (minutes) apply', (tester) async {
    final captured = await _pumpControls(tester);
    await _openCustom(tester, 'Step');
    expect(find.text('Step Offset'), findsOneWidget);
    expect(find.text('Seconds'), findsOneWidget);
    await _enterAndApply(tester, '45');
    expect(captured.step, 45);
    expect(find.text('45s'), findsOneWidget); // live slider badge
    final stepBtn = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const ValueKey('preset-custom-Step')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(stepBtn.style?.backgroundColor?.resolve({}), isNotNull);

    await _openCustom(tester, 'Gap');
    expect(find.text('Batch Gap'), findsOneWidget);
    expect(find.text('Minutes'), findsOneWidget);
    await _enterAndApply(tester, '4');
    expect(captured.gap, 240);
    expect(find.text('4m'), findsOneWidget); // live slider badge
    final gapBtn = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const ValueKey('preset-custom-Gap')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(gapBtn.style?.backgroundColor?.resolve({}), isNotNull);
  });

  testWidgets('custom Pause rejects 0 and keeps dialog open', (tester) async {
    final captured = await _pumpControls(tester);
    await _openCustom(tester, 'Pause');
    expect(find.text('Session Pause Threshold'), findsOneWidget);
    await _enterAndApply(tester, '0');
    expect(find.text('Enter a number above 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('custom-timing-field')), findsOneWidget);
    expect(captured.pause, isNull);
  });
}