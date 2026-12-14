import 'package:material_ui/material_ui.dart';
import '../zone1/media_item_model.dart';
import 'preset_selector.dart';

/// The three timeline preset rows (Step / Pause / Gap) used on Home.
class TimelinePresetControls extends StatelessWidget {
  final int stepSec;
  final int pauseSec;
  final int gapSec;
  final ValueChanged<int> onStep;
  final ValueChanged<int> onPause;
  final ValueChanged<int> onGap;

  const TimelinePresetControls({
    super.key,
    required this.stepSec,
    required this.pauseSec,
    required this.gapSec,
    required this.onStep,
    required this.onPause,
    required this.onGap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PresetSelector(
          label: 'Step',
          presets: TimelineSettings.stepOffsetPresetsSec,
          selected: stepSec,
          formatter: (s) => '${s}s',
          onSelected: onStep,
        ),
        PresetSelector(
          label: 'Pause',
          presets: TimelineSettings.sessionPausePresetsSec,
          selected: pauseSec,
          formatter: (s) => '${s}s',
          onSelected: onPause,
        ),
        PresetSelector(
          label: 'Gap',
          presets: TimelineSettings.batchGapPresetsSec,
          selected: gapSec,
          formatter: (s) => s == 0 ? 'Off' : (s % 60 == 0 ? '${s ~/ 60}m' : '${s}s'),
          onSelected: onGap,
        ),
      ],
    );
  }
}
