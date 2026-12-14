import 'package:material_ui/material_ui.dart';

/// A horizontal row of [ChoiceChip] presets for a single timeline setting.
class PresetSelector extends StatelessWidget {
  final String label;
  final List<int> presets;
  final int selected;
  final String Function(int) formatter;
  final ValueChanged<int> onSelected;

  const PresetSelector({
    super.key,
    required this.label,
    required this.presets,
    required this.selected,
    required this.formatter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 52, child: Text(label)),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: presets.map((v) {
                return ChoiceChip(
                  label: Text(formatter(v)),
                  selected: v == selected,
                  onSelected: (_) => onSelected(v),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
