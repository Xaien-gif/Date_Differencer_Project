import 'package:material_ui/material_ui.dart';

/// Preserve GPS location switch (V2.2). Default is OFF in Home, which
/// keeps the V1 privacy behaviour (GPS stripped). The top padding is
/// built in so Home needs no extra spacer around this toggle.
class PreserveGpsToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PreserveGpsToggle({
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
              Icons.location_on_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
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
