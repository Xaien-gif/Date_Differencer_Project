import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'plan_detail_row.dart';
import 'plan_display_format.dart';

/// Opens the tap-to-inspect modal bottom sheet for one preview card.
Future<void> showPlanCardSheet(
  BuildContext context, {
  required int index,
  required DryRunItem item,
  required ResolvedMediaItem? resolved,
  required TimelineSettings settings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => PlanCardSheet(
      index: index,
      item: item,
      resolved: resolved,
      settings: settings,
    ),
  );
}

/// Tap-to-inspect sheet: every raw field V1 actually holds for one item.
///
/// Honest limit: Zone 2 reads no EXIF/GPS tags and no video metadata, so
/// there are no DateTimeOriginal/GPS/CreationDate values to show. The winning
/// source in V1 is MediaStore `DATE_MODIFIED` (`dateModifiedSec`, see
/// TimelineCalculator), which is what Row 1 of the card names. The sheet
/// therefore lists the real raw fields only — never URIs/paths, never faked
/// tags. Full (untruncated) names are shown here; cards stay compact.
class PlanCardSheet extends StatelessWidget {
  final int index;
  final DryRunItem item;
  final ResolvedMediaItem? resolved;
  final TimelineSettings settings;

  const PlanCardSheet({
    super.key,
    required this.index,
    required this.item,
    required this.resolved,
    required this.settings,
  });

  static String _hint(ResolvedMediaItem? r) {
    final hint = r?.realFormatHint?.trim().toUpperCase() ?? '';
    return hint.isEmpty ? 'unknown' : hint;
  }

  @override
  Widget build(BuildContext context) {
    final adj = item.assignedTimeSec - item.originalTimeSec;
    final modifiedSec = resolved?.dateModifiedSec ?? item.originalTimeSec;
    final warnings = item.warningBadges.isEmpty
        ? 'None'
        : item.warningBadges.map((b) => b.labelFor(settings)).join(', ');
    final titleStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Colors.purple.shade700,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(formatFinalNumber(index), style: titleStyle),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Raw fields',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            PlanRow(
              'Source (MediaStore)',
              formatReadableDate(item.originalTimeSec),
            ),
            PlanRow('DATE_MODIFIED (sec)', '$modifiedSec'),
            PlanRow(
              'Resolved time',
              formatReadableDate(item.assignedTimeSec),
              bold: true,
              pillText: adj != 0 ? formatAdjustment(adj) : null,
            ),
            PlanRow(
              'Source MediaStore ID',
              resolved?.mediaStoreId?.toString() ?? 'unknown',
            ),
            PlanRow('Share order', '${item.incomingOrder}'),
            PlanRow('Detected format', _hint(resolved)),
            PlanRow('Animated', '${resolved?.isAnimated ?? false}'),
            PlanRow(
              'Original file',
              breakableFilename(item.originalName),
              valueMaxLines: 2,
            ),
            PlanRow(
              'Output file',
              breakableFilename(item.targetName),
              valueMaxLines: 2,
            ),
            PlanRow('Warnings', warnings, valueMaxLines: 2),
            const SizedBox(height: 8),
            Text(
              'V1 reads no EXIF/GPS or video tags. Zone 2 returns only '
              'MediaStore DATE_MODIFIED, MediaStore ID, sniffed format, '
              'and the animated flag — those raw fields are listed above.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
