import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'plan_detail_row.dart';

/// Warning badge pills for one preview card (extracted from PlanCard
/// during Phase C so the card stays under the 170-line cap).
/// Slim pills matching the Detected pill height (owner 2026-12-15):
/// reused [PlanPill] sizing instead of tall Material chips.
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
            (b) => PlanPill(
              text: b.labelFor(settings),
              bg: Colors.grey.shade200,
              fg: Colors.grey.shade800,
            ),
          )
          .toList(),
    );
  }
}
