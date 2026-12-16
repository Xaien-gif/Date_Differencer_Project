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

/// Tap-to-inspect sheet: every raw field actually held for one item.
/// V3.1: Zone 2 also sniffs embedded dates read-only at intake
/// (EXIF DateTimeOriginal/Date Digitized/GPS stamp for photos, MP4
/// header Media Created for videos). The timeline anchor is the
/// embedded DateTimeOriginal when valid, else MediaStore
/// `DATE_MODIFIED`; filesystem fields below stay untouched. Real
/// raw fields only — never URIs/paths, never faked tags.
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
    Widget section(String title) => Padding(padding: const EdgeInsets.only(top: 10, bottom: 2), child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade700)));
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
              'Timeline anchor',
              formatReadableDate(item.originalTimeSec),
            ),
            PlanRow(
              'Resolved time',
              formatReadableDate(item.assignedTimeSec),
              bold: true,
              pillText: adj != 0 ? formatAdjustment(adj) : null,
            ),
            section('Embedded Media Dates (Inside File)'),
            PlanRow('DateTimeOriginal', formatReadableDate(resolved?.embeddedDateTimeOriginalSec ?? 0)),
            PlanRow('Date Digitized', formatReadableDate(resolved?.embeddedDateTimeDigitizedSec ?? 0)),
            PlanRow('GPS Date Stamp', resolved?.embeddedGpsDateStamp ?? 'Unknown'),
            PlanRow('Media Created', formatReadableDate(resolved?.embeddedMediaCreatedSec ?? 0)),
            section('Filesystem Dates (Android)'),
            PlanRow('Date Modified', formatReadableDate(modifiedSec)),
            PlanRow('Date Added', formatReadableDate(resolved?.dateAddedSec ?? 0)),
            PlanRow('DATE_MODIFIED (sec)', '$modifiedSec'),
            section('File & Pipeline Details'),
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
            PlanRow('Detected format', _hint(resolved)),
            PlanRow('Media type', item.isVideo ? 'Video' : 'Image'),
            PlanRow(
              'Source MediaStore ID',
              resolved?.mediaStoreId?.toString() ?? 'unknown',
            ),
            PlanRow('Share order', '${item.incomingOrder}'),
            PlanRow('Animated', '${resolved?.isAnimated ?? false}'),
            PlanRow('Warnings', warnings, valueMaxLines: 2),
            const SizedBox(height: 8),
            Text(
              'Zone 2 returns MediaStore DATE_MODIFIED/DATE_ADDED plus '
              'sniffed embedded dates (EXIF for photos, MP4 header for '
              'videos), MediaStore ID, format, and animated/video flags. '
              'Videos export losslessly; MP4/MOV outputs get patched '
              'header dates.',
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
