import 'package:material_ui/material_ui.dart';

/// One limiter row: icon + title + current-value pill, helper line, chips.
/// Extracted from DisplayLimitControls to keep files under 170 lines.
class LimiterRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final String helper;
  final List<int> presets;
  final int? selected;
  final int? custom;
  final String keyPrefix;
  final ValueChanged<int?> onPreset;
  final VoidCallback onCustomTap;

  const LimiterRow({
    super.key,
    required this.title,
    required this.icon,
    required this.helper,
    required this.presets,
    required this.selected,
    required this.custom,
    required this.keyPrefix,
    required this.onPreset,
    required this.onCustomTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                selected == null ? 'Full' : '$selected',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          helper,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in presets)
              ChoiceChip(
                key: ValueKey('$keyPrefix-$p'),
                label: Text('$p'),
                selected: selected == p,
                onSelected: (_) => onPreset(p),
              ),
            ChoiceChip(
              key: ValueKey('$keyPrefix-custom'),
              label: Text(custom == null ? 'Custom' : 'Custom $custom'),
              selected: custom != null && selected == custom,
              onSelected: (_) => onCustomTap(),
            ),
            ChoiceChip(
              key: ValueKey('$keyPrefix-full'),
              label: const Text('Full'),
              selected: selected == null,
              onSelected: (_) => onPreset(null),
            ),
          ],
        ),
      ],
    );
  }
}
