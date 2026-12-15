import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'custom_timing_dialog.dart';
import 'preset_selector.dart';

/// Step Offset, Session Pause Threshold, and Batch Gap preset rows
/// (V2.2 adds a Custom chip per row: Step/Pause typed in seconds,
/// Gap typed in minutes and converted to seconds for Zone 1).
class TimelinePresetControls extends StatefulWidget {
  final int stepSec;
  final int pauseSec;
  final int gapSec;
  final ValueChanged<int> onStep;
  final ValueChanged<int> onPause;
  final ValueChanged<int> onGap;

  /// V2.4 restore seeds: previously saved custom numbers re-shown as
  /// Custom chips (kept even after another preset is tapped).
  final int? initialCustomStepSec;
  final int? initialCustomPauseSec;
  final int? initialCustomGapSec;

  /// V2.4: report every newly applied custom so Home can persist it.
  final ValueChanged<int?>? onCustomStepChanged;
  final ValueChanged<int?>? onCustomPauseChanged;
  final ValueChanged<int?>? onCustomGapChanged;

  const TimelinePresetControls({
    super.key,
    required this.stepSec,
    required this.pauseSec,
    required this.gapSec,
    required this.onStep,
    required this.onPause,
    required this.onGap,
    this.initialCustomStepSec,
    this.initialCustomPauseSec,
    this.initialCustomGapSec,
    this.onCustomStepChanged,
    this.onCustomPauseChanged,
    this.onCustomGapChanged,
  });

  @override
  State<TimelinePresetControls> createState() =>
      _TimelinePresetControlsState();
}

class _TimelinePresetControlsState extends State<TimelinePresetControls> {
  int? _customStepSec;
  int? _customPauseSec;
  int? _customGapSec;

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
    // V2.4: adopt restored seeds only when Home pushes new ones.
    if (widget.initialCustomStepSec != oldWidget.initialCustomStepSec) _customStepSec = widget.initialCustomStepSec;
    if (widget.initialCustomPauseSec != oldWidget.initialCustomPauseSec) _customPauseSec = widget.initialCustomPauseSec;
    if (widget.initialCustomGapSec != oldWidget.initialCustomGapSec) _customGapSec = widget.initialCustomGapSec;
  }

  Future<void> _askStep() async {
    final value = await askCustomTiming(
      context,
      title: 'Step Offset',
      unitLabel: 'Seconds',
      hintText: 'e.g. 45',
      initial: _customStepSec,
    );
    if (value != null && mounted) {
      setState(() => _customStepSec = value);
      widget.onCustomStepChanged?.call(value);
      widget.onStep(value);
    }
  }

  Future<void> _askPause() async {
    final value = await askCustomTiming(
      context,
      title: 'Session Pause Threshold',
      unitLabel: 'Seconds',
      hintText: 'e.g. 90',
      initial: _customPauseSec,
    );
    if (value != null && mounted) {
      setState(() => _customPauseSec = value);
      widget.onCustomPauseChanged?.call(value);
      widget.onPause(value);
    }
  }

  Future<void> _askGap() async {
    final minutes = await askCustomTiming(
      context,
      title: 'Batch Gap',
      unitLabel: 'Minutes',
      hintText: 'e.g. 4',
      initial: _customGapSec == null ? null : _customGapSec! ~/ 60,
    );
    if (minutes != null && mounted) {
      final seconds = minutes * 60;
      setState(() => _customGapSec = seconds);
      widget.onCustomGapChanged?.call(seconds);
      widget.onGap(seconds);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PresetSelector(
            label: 'Step',
            presets: TimelineSettings.stepOffsetPresetsSec,
            selected: widget.stepSec,
            formatter: (s) => '${s}s',
            onSelected: widget.onStep,
            customLabel: _customStepSec == null
                ? null
                : 'Custom ${_customStepSec}s',
            customSelected:
                _customStepSec != null && widget.stepSec == _customStepSec,
            onCustomTap: _askStep,
          ),
          PresetSelector(
            label: 'Pause',
            presets: TimelineSettings.sessionPausePresetsSec,
            selected: widget.pauseSec,
            formatter: (s) => '${s}s',
            onSelected: widget.onPause,
            customLabel: _customPauseSec == null
                ? null
                : 'Custom ${_customPauseSec}s',
            customSelected:
                _customPauseSec != null && widget.pauseSec == _customPauseSec,
            onCustomTap: _askPause,
          ),
          PresetSelector(
            label: 'Gap',
            presets: TimelineSettings.batchGapPresetsSec,
            selected: widget.gapSec,
            formatter: (s) => s == 0 ? 'Off' : '${s ~/ 60}m',
            onSelected: widget.onGap,
            customLabel: _customGapSec == null
                ? null
                : 'Custom ${_customGapSec! ~/ 60}m',
            customSelected:
                _customGapSec != null && widget.gapSec == _customGapSec,
            onCustomTap: _askGap,
          ),
        ],
      ),
    ),
  );
}
