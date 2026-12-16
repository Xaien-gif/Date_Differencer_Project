// lib/zone3/home_plan_section.dart
import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_list.dart';

/// Home preview cards, shown below File Destination inside the scroll
/// area. The Review CTA is pinned in Home's bottomNavigationBar (V4.1),
/// so this section only carries the hint + shrink-wrapped animated list.
class HomePlanSection extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;
  final List<ResolvedMediaItem> resolvedItems;
  final int version;
  final DisplayLimits displayLimits;

  const HomePlanSection({
    super.key,
    required this.plan,
    required this.settings,
    this.resolvedItems = const [],
    required this.version,
    this.displayLimits = const DisplayLimits(),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan.isNotEmpty) ...[
          const SizedBox(height: 6),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    previewHintText(plan.length, displayLimits.previewLimit),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: PlanListView(
            plan: plan,
            settings: settings,
            resolvedItems: resolvedItems,
            displayLimits: displayLimits,
            shrinkWrap: true,
            key: ValueKey(version),
          ),
        ),
      ],
    );
  }
}