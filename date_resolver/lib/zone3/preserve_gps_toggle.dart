import 'package:material_ui/material_ui.dart';

import 'home_section_card.dart';

/// Preserve GPS location switch (V2.2; restyled V4.1). Default is
/// OFF in Home, which keeps the V1 privacy behaviour (GPS stripped).
class PreserveGpsToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PreserveGpsToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    shape: HomeSectionCard.outlinedShape(context),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const HomeIconBadge(icon: Icons.location_on_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Preserve GPS location',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  value
                      ? 'Copied when the source photo has it.'
                      : 'Off strips location (privacy default).',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );
}
