// lib/zone3/home_slider_row.dart
import 'package:material_ui/material_ui.dart';

import 'home_section_card.dart';

/// Generic V4.1 slider row (Zone 3): title + subtitle on the left,
/// outlined "Custom" pill + solid purple live badge on the right,
/// smooth slider below with min/max end labels.
///
/// SMOOTHNESS RULE: dragging updates only this widget's local state
/// (thumb + badge glide at 60fps via [_local]); the committed
/// [value] prop changes — and with it plan rebuilds / persistence in
/// the parent — ONLY through [onCommit], fired on `onChangeEnd`.
class HomeSliderRow extends StatefulWidget {
  final String title;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double value) badgeLabel;
  final String minLabel;
  final String maxLabel;

  /// Highlight the Custom pill (value came from the custom dialog).
  final bool customSelected;
  final VoidCallback? onCustomTap;
  final Key? customKey;

  /// Fired exactly once when the drag ends — the only commit point.
  final ValueChanged<double> onCommit;

  const HomeSliderRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.badgeLabel,
    required this.minLabel,
    required this.maxLabel,
    this.customSelected = false,
    this.onCustomTap,
    this.customKey,
    required this.onCommit,
  });

  @override
  State<HomeSliderRow> createState() => _HomeSliderRowState();
}

class _HomeSliderRowState extends State<HomeSliderRow> {
  late double _local;
  late double _reported;

  double _clamp(double v) => v.clamp(widget.min, widget.max);

  @override
  void initState() {
    super.initState();
    _local = _clamp(widget.value);
    _reported = _local;
  }

  @override
  void didUpdateWidget(HomeSliderRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = _clamp(widget.value);
    if (incoming != _reported) {
      _local = incoming;
      _reported = incoming;
    }
  }

  void _drag(double v) {
    setState(() => _local = v);
    _reported = v;
  }

  void _end(double v) {
    _reported = v;
    widget.onCommit(v);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    style: TextStyle(fontSize: 12, color: scheme.outline),
                  ),
                ],
              ),
            ),
            if (widget.onCustomTap != null) ...[
              OutlinedPill(
                key: widget.customKey,
                label: 'Custom',
                selected: widget.customSelected,
                solidSelected: true,
                showCheckmark: false,
                onPressed: widget.onCustomTap,
              ),
              const SizedBox(width: 8),
            ],
            ValueBadge(text: widget.badgeLabel(_local)),
          ],
        ),
        Slider(
          value: _local,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          onChanged: _drag,
          onChangeEnd: _end,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Text(
                widget.minLabel,
                style: TextStyle(fontSize: 11, color: scheme.outline),
              ),
              const Spacer(),
              Text(
                widget.maxLabel,
                style: TextStyle(fontSize: 11, color: scheme.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}