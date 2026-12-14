import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'plan_list.dart';

/// Home bottom section: Review Dry Run button + animated plan preview.
/// The plan list is shrink-wrapped so the whole Home page scrolls as one
/// (folder field stays reachable with the keyboard open).
class HomePlanSection extends StatelessWidget {
  final bool hasPlan;
  final VoidCallback? onReview;
  final List<DryRunItem> plan;
  final TimelineSettings settings;
  final List<ResolvedMediaItem> resolvedItems;
  final int version;

  const HomePlanSection({
    super.key,
    required this.hasPlan,
    required this.onReview,
    required this.plan,
    required this.settings,
    this.resolvedItems = const [],
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: hasPlan ? onReview : null,
          child: const Text('Review Dry Run'),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: PlanListView(
            plan: plan,
            settings: settings,
            resolvedItems: resolvedItems,
            shrinkWrap: true,
            key: ValueKey(version),
          ),
        ),
      ],
    );
  }
}
