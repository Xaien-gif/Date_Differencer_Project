import 'package:material_ui/material_ui.dart';

/// Preserve photo details switch (V3.1). Default is ON in Home:
/// camera/shot EXIF (make, model, lens, ISO, shutter, aperture,
/// focal length) is copied into exported JPGs. This never copies
/// GPS — location stays governed only by the GPS switch above.
/// The top padding is built in so Home needs no extra spacer.
class PreservePhotoDetailsToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PreservePhotoDetailsToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.camera_alt_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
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
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}
