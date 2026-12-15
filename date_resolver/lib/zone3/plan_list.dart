import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_card.dart';

/// Scrollable list of Zone 1 dry-run plan items as cleaner preview cards
/// (Phase A, see [PlanCard]). Display only: formatting/truncation never
/// changes the real export names, times, or processing order.
class PlanListView extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;

  /// Zone 2 resolved items, joined to plan items by [DryRunItem.incomingOrder].
  /// Carries the official MediaStore ID, raw modified sec, and sniffed format.
  final List<ResolvedMediaItem> resolvedItems;

  /// Phase C display limiters (filename truncation + preview card count).
  /// Display only — never changes the real export names, times, or processing.
  final DisplayLimits displayLimits;

  /// True when nested inside another scrollable (Home page): size to content
  /// and let the outer scrollable handle dragging.
  final bool shrinkWrap;

  const PlanListView({
    super.key,
    required this.plan,
    this.settings = const TimelineSettings(),
    this.resolvedItems = const [],
    this.displayLimits = const DisplayLimits(),
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final byOrder = {
      for (final item in resolvedItems) item.incomingOrder: item,
    };
    final visibleCount = visiblePlanCount(plan.length, displayLimits.previewLimit);
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: visibleCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = plan[index];
        return PlanCard(
          index: index,
          item: item,
          resolved: byOrder[item.incomingOrder],
          settings: settings,
          filenameLimit: displayLimits.filenameLimit,
        );
      },
    );
  }
}
