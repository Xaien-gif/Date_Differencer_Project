import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';

/// Scrollable list of Zone 1 dry-run plan items.
/// Shows original -> target name, original vs assigned time, warning badges.
class PlanListView extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;

  /// True when nested inside another scrollable (Home page): size to content
  /// and let the outer scrollable handle dragging.
  final bool shrinkWrap;

  const PlanListView({
    super.key,
    required this.plan,
    this.settings = const TimelineSettings(),
    this.shrinkWrap = false,
  });

  static String formatTime(int sec) {
    final d = DateTime.fromMillisecondsSinceEpoch(sec * 1000);
    String p(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}:${p(d.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: plan.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) => _tile(plan[index]),
    );
  }

  static String _extension(String name) {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  /// A `.png`-named file can really be WEBP bytes (sniffed in Zone 2, flagged
  /// with the webpToJpg badge in Zone 1). Say so, so `.png -> .jpg` with a
  /// `WEBP → JPG` badge does not look like a mismatch. Output is always JPG.
  static String fromLabel(DryRunItem item) {
    final mismatched =
        item.warningBadges.contains(WarningBadge.webpToJpg) &&
        _extension(item.originalName) != 'webp';
    final suffix = mismatched ? ' (actual: WEBP)' : '';
    return 'From: ${item.originalName}$suffix';
  }

  Widget _tile(DryRunItem item) {
    return ListTile(
      title: Text(item.targetName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(fromLabel(item)),
          Text('Original: ${formatTime(item.originalTimeSec)}'),
          Text('Assigned: ${formatTime(item.assignedTimeSec)}'),
          if (item.warningBadges.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: item.warningBadges
                  .map(
                    (b) => Chip(
                      label: Text(b.labelFor(settings)),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
