import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';

/// Scrollable list of Zone 1 dry-run plan items.
/// Shows sorted position, incoming #, MediaStore details, original ->
/// target name, original vs assigned time, and warning badges.
class PlanListView extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;

  /// Zone 2 resolved items, joined to plan items by [DryRunItem.incomingOrder].
  /// Carries the official MediaStore ID, raw modified sec, format, animated flag.
  final List<ResolvedMediaItem> resolvedItems;

  /// True when nested inside another scrollable (Home page): size to content
  /// and let the outer scrollable handle dragging.
  final bool shrinkWrap;

  const PlanListView({
    super.key,
    required this.plan,
    this.settings = const TimelineSettings(),
    this.resolvedItems = const [],
    this.shrinkWrap = false,
  });

  static String formatTime(int sec) {
    final d = DateTime.fromMillisecondsSinceEpoch(sec * 1000);
    String p(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}:${p(d.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final byOrder = {
      for (final item in resolvedItems) item.incomingOrder: item,
    };
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: plan.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = plan[index];
        return _tile(index, item, byOrder[item.incomingOrder]);
      },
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

  /// Official tracking line restored from the old Zone 2A hook display:
  /// incoming share position, raw modified sec, MediaStore ID, sniffed
  /// format, animated flag. [DryRunItem] alone drops the last four fields.
  static String detailsLabel(DryRunItem item, ResolvedMediaItem? resolved) {
    if (resolved == null) return '#${item.incomingOrder}';
    return [
      '#${item.incomingOrder}',
      'dateModifiedSec: ${resolved.dateModifiedSec}',
      'id: ${resolved.mediaStoreId ?? 'unknown'}',
      'format: ${resolved.realFormatHint ?? 'unknown'}',
      'animated: ${resolved.isAnimated}',
    ].join(' | ');
  }

  Widget _tile(int index, DryRunItem item, ResolvedMediaItem? resolved) {
    return ListTile(
      title: Text('${index + 1}. ${item.targetName}'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(detailsLabel(item, resolved)),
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
