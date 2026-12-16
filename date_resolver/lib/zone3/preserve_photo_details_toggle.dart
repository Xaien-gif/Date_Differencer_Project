import 'package:material_ui/material_ui.dart';

import 'home_section_card.dart';

/// Preserve photo details switch (V3.1; restyled V4.1). Default is
/// ON in Home: camera/shot EXIF is copied into exported JPGs. This
/// never copies GPS — location stays governed by the GPS switch.
class PreservePhotoDetailsToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PreservePhotoDetailsToggle({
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
          const HomeIconBadge(icon: Icons.camera_alt_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Preserve photo details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  value
                      ? 'Camera info copied to exports. GPS stays separate.'
                      : 'Off strips camera tags from exports.',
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
