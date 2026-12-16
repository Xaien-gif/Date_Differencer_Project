// lib/zone3/plan_list.dart
import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_card.dart';

/// Scrollable list of Zone 1 dry-run plan items as cleaner preview cards.
/// Optional [header] scrolls smoothly at index 0 above the plan cards.
/// Display only: formatting/truncation never changes real export data.
class PlanListView extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;
  final List<ResolvedMediaItem> resolvedItems;
  final DisplayLimits displayLimits;
  final bool shrinkWrap;
  final Widget? header;
  final EdgeInsetsGeometry? padding;

  const PlanListView({
    super.key,
    required this.plan,
    this.settings = const TimelineSettings(),
    this.resolvedItems = const [],
    this.displayLimits = const DisplayLimits(),
    this.shrinkWrap = false,
    this.header,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final byOrder = {
      for (final item in resolvedItems) item.incomingOrder: item,
    };
    final hasHeader = header != null;
    final visibleCount = visiblePlanCount(
      plan.length,
      displayLimits.previewLimit,
    );
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: padding,
      itemCount: visibleCount + (hasHeader ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (hasHeader && index == 0) return header!;
        final planIndex = hasHeader ? index - 1 : index;
        final item = plan[planIndex];
        return PlanCard(
          index: planIndex,
          item: item,
          resolved: byOrder[item.incomingOrder],
          settings: settings,
          filenameLimit: displayLimits.filenameLimit,
        );
      },
    );
  }
}