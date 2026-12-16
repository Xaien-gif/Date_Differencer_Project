import 'package:material_ui/material_ui.dart';

import 'custom_timing_dialog.dart';
import 'home_section_card.dart';
import 'home_slider_row.dart';

/// V4.1 Timing Rules card: Step / Pause / Gap as smooth sliders with
/// a Custom pill per row (Step/Pause in seconds, Gap in minutes ->
/// converted to seconds for Zone 1). Dragging is local to each row;
/// Home commits (rebuild + persist) only on drag end. Public API
/// unchanged from the chip version (V2.2/V2.4 restore seeds).
class TimelinePresetControls extends StatefulWidget {
  final int stepSec, pauseSec, gapSec;
  final ValueChanged<int> onStep, onPause, onGap;
  final int? initialCustomStepSec, initialCustomPauseSec, initialCustomGapSec;
  final ValueChanged<int?>? onCustomStepChanged, onCustomPauseChanged, onCustomGapChanged;

  const TimelinePresetControls({
    super.key,
    required this.stepSec, required this.pauseSec, required this.gapSec,
    required this.onStep, required this.onPause, required this.onGap,
    this.initialCustomStepSec, this.initialCustomPauseSec, this.initialCustomGapSec,
    this.onCustomStepChanged, this.onCustomPauseChanged, this.onCustomGapChanged,
  });

  @override
  State<TimelinePresetControls> createState() => _TimelinePresetControlsState();
}

class _TimelinePresetControlsState extends State<TimelinePresetControls> {
  int? _customStepSec, _customPauseSec, _customGapSec;

  @override
  void initState() {
    super.initState();
    _customStepSec = widget.initialCustomStepSec;
    _customPauseSec = widget.initialCustomPauseSec;
    _customGapSec = widget.initialCustomGapSec;
  }

  @override
  void didUpdateWidget(TimelinePresetControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCustomStepSec != oldWidget.initialCustomStepSec) _customStepSec = widget.initialCustomStepSec;
    if (widget.initialCustomPauseSec != oldWidget.initialCustomPauseSec) _customPauseSec = widget.initialCustomPauseSec;
    if (widget.initialCustomGapSec != oldWidget.initialCustomGapSec) _customGapSec = widget.initialCustomGapSec;
  }

  Future<void> _askStep() async {
    final value = await askCustomTiming(context, title: 'Step Offset',
        unitLabel: 'Seconds', hintText: 'e.g. 45', initial: _customStepSec);
    if (value != null && mounted) {
      setState(() => _customStepSec = value);
      widget.onCustomStepChanged?.call(value);
      widget.onStep(value);
    }
  }

  Future<void> _askPause() async {
    final value = await askCustomTiming(context, title: 'Session Pause Threshold',
        unitLabel: 'Seconds', hintText: 'e.g. 90', initial: _customPauseSec);
    if (value != null && mounted) {
      setState(() => _customPauseSec = value);
      widget.onCustomPauseChanged?.call(value);
      widget.onPause(value);
    }
  }

  Future<void> _askGap() async {
    final minutes = await askCustomTiming(context, title: 'Batch Gap',
        unitLabel: 'Minutes', hintText: 'e.g. 4',
        initial: _customGapSec == null ? null : _customGapSec! ~/ 60);
    if (minutes != null && mounted) {
      final seconds = minutes * 60;
      setState(() => _customGapSec = seconds);
      widget.onCustomGapChanged?.call(seconds);
      widget.onGap(seconds);
    }
  }

  static String _fmtPause(double v) {
    final s = v.round();
    if (s == 0) return 'Off';
    if (s < 60) return '${s}s';
    return s % 60 == 0 ? '${s ~/ 60}m' : '${s}s';
  }

  @override
  Widget build(BuildContext context) => HomeSectionCard(
    icon: Icons.schedule, title: 'Timing Rules',
    subtitle: 'Control the timing between photos.',
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      HomeSliderRow(title: 'Step', subtitle: 'Time added between each photo.',
        value: widget.stepSec.toDouble(), min: 1, max: 60, divisions: 59,
        badgeLabel: (v) => '${v.round()}s', minLabel: '1s', maxLabel: '60s',
        customKey: const ValueKey('preset-custom-Step'),
        customSelected: _customStepSec != null && widget.stepSec == _customStepSec,
        onCustomTap: _askStep, onCommit: (v) => widget.onStep(v.round())),
      const SizedBox(height: 16),
      HomeSliderRow(title: 'Pause', subtitle: 'Delay after batch.',
        value: widget.pauseSec.toDouble(), min: 0, max: 300, divisions: 60,
        badgeLabel: _fmtPause, minLabel: 'Off', maxLabel: '5m',
        customKey: const ValueKey('preset-custom-Pause'),
        customSelected: _customPauseSec != null && widget.pauseSec == _customPauseSec,
        onCustomTap: _askPause, onCommit: (v) => widget.onPause(v.round())),
      const SizedBox(height: 16),
      HomeSliderRow(title: 'Gap', subtitle: 'Break threshold.',
        value: widget.gapSec.toDouble(), min: 0, max: 1800, divisions: 30,
        badgeLabel: (v) => v.round() == 0 ? 'Off' : '${v.round() ~/ 60}m',
        minLabel: 'Off', maxLabel: '30m',
        customKey: const ValueKey('preset-custom-Gap'),
        customSelected: _customGapSec != null && widget.gapSec == _customGapSec,
        onCustomTap: _askGap, onCommit: (v) => widget.onGap(v.round())),
    ]),
  );
}
