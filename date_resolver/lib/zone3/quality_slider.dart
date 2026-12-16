import 'package:material_ui/material_ui.dart';

import 'home_section_card.dart';

/// Slider helper text, e.g. `90 · High Quality`. Below 60 the wording
/// warns honestly that photos may look soft.
String qualityLabel(int quality) {
  final q = quality.clamp(1, 100);
  final tier = switch (q) {
    >= 90 => 'High Quality',
    >= 70 => 'Good Quality',
    >= 60 => 'Balanced Quality',
    _ => 'Low Quality — photos may look soft',
  };
  return '$q · $tier';
}

/// JPG quality slider with LOCAL visual state (V2.3 smoothness fix).
///
/// Dragging updates only this widget via [State.setState] — the slider
/// thumb and its label — and forwards each value through [onChanged].
/// The parent stores the value silently (no `setState`, no rebuild), so
/// Home/plan widgets never rebuild per drag frame on low-end devices.
///
/// [_reported] tracks the last value the parent is known to hold: values
/// this slider reported itself, or the prop it was last synced from. A
/// prop differing from [_reported] is a genuine external change and is
/// adopted; a stale prop echoed back after a rebuild is ignored.
class QualitySlider extends StatefulWidget {
  final int quality;
  final ValueChanged<int> onChanged;

  /// Fired once when the drag ends (V2.4: persist quality once per
  /// drag instead of writing storage on every drag frame).
  final ValueChanged<int>? onChangeEnd;

  const QualitySlider({
    super.key,
    required this.quality,
    required this.onChanged,
    this.onChangeEnd,
  });

  @override
  State<QualitySlider> createState() => _QualitySliderState();
}

class _QualitySliderState extends State<QualitySlider> {
  late int _quality;
  late int _reported;

  static int _clamp(int v) => v.clamp(1, 100);

  @override
  void initState() {
    super.initState();
    _quality = _clamp(widget.quality);
    _reported = _quality;
  }

  @override
  void didUpdateWidget(QualitySlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = _clamp(widget.quality);
    if (incoming != _reported) {
      _quality = incoming;
      _reported = incoming;
    }
  }

  void _drag(double v) {
    final q = _clamp(v.round());
    setState(() => _quality = q);
    _reported = q;
    widget.onChanged(q);
  }

  @override
  Widget build(BuildContext context) {
    final low = _quality < 60;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // V4.1: "Quality" label left, live purple badge right (orange
        // below 60); badge lives in local state so it glides on drag.
        Row(
          children: [
            const Text(
              'Quality',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Flexible(
              child: ValueBadge(
                text: qualityLabel(_quality),
                color: low ? Colors.orange.shade800 : null,
              ),
            ),
          ],
        ),
        Slider(
          value: _quality.toDouble(),
          min: 1,
          max: 100,
          divisions: 99,
          label: '$_quality',
          onChanged: _drag,
          onChangeEnd: widget.onChangeEnd == null
              ? null
              : (v) => widget.onChangeEnd!(_clamp(v.round())),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Text('Min', style: TextStyle(fontSize: 11, color: scheme.outline)),
              const Spacer(),
              Text('Max', style: TextStyle(fontSize: 11, color: scheme.outline)),
            ],
          ),
        ),
      ],
    );
  }
}
