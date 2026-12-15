import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';

/// Warning badge chips for one preview card (extracted from PlanCard
/// during Phase C so the card stays under the 170-line cap).
class PlanCardBadges extends StatelessWidget {
  final List<WarningBadge> badges;
  final TimelineSettings settings;

  const PlanCardBadges({
    super.key,
    required this.badges,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: badges
          .map(
            (b) => Chip(
              label: Text(b.labelFor(settings)),
              visualDensity: VisualDensity.compact,
            ),
          )
          .toList(),
    );
  }
}
