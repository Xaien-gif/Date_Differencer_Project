import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_card_grid.dart';
import 'plan_card_header.dart';
import 'plan_card_thumbnail.dart';
import 'plan_card_sheet.dart';
import 'plan_detail_row.dart';
import 'plan_display_format.dart';
import 'plan_time_row.dart';

/// One Dry Run preview card (owner-locked numbering: big `#1` = final
/// resolved position, "Share order" = incoming order). Original/Resolved
/// rows flush right (owner 2026-12-15). Display only — never changes export.
class PlanCard extends StatelessWidget {
  final int index;
  final DryRunItem item;
  final ResolvedMediaItem? resolved;
  final TimelineSettings settings;
  final int? filenameLimit;

  const PlanCard({
    super.key,
    required this.index,
    required this.item,
    required this.resolved,
    required this.settings,
    this.filenameLimit,
  });

  @override
  Widget build(BuildContext context) {
    final adjustment = item.assignedTimeSec - item.originalTimeSec;
    final origDate = formatReadableDate(item.originalTimeSec);
    final resDate = formatReadableDate(item.assignedTimeSec);
    final pill = adjustment != 0 ? formatAdjustment(adjustment) : null;
    // Shared timestamp column = wider date (both dates start on one line).
    double mw(String s, FontWeight w) =>
        measureTextWidth(context, s, TextStyle(fontSize: 13, fontWeight: w));
    final w0 = mw(origDate, FontWeight.normal);
    final w1 = mw(resDate, FontWeight.w700);
    final timestampWidth = (w0 > w1 ? w0 : w1) + 2;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => showPlanCardSheet(
            context,
            index: index,
            item: item,
            resolved: resolved,
            settings: settings,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // V3.2: 64dp thumbnail left; header text (filename +
                // Detected/pills) fills the remaining width.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlanCardThumbnail(
                      uriString: item.uriString,
                      isVideo: item.isVideo,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PlanCardHeader(
                        index: index,
                        item: item,
                        resolved: resolved,
                        settings: settings,
                        filenameLimit: filenameLimit,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                PlanTimeRow(
                  'Original time',
                  origDate,
                  pillSlotText: pill,
                  timestampWidth: timestampWidth,
                ),
                const SizedBox(height: 6),
                PlanTimeRow(
                  'Resolved time',
                  resDate,
                  bold: true,
                  pillText: pill,
                  timestampWidth: timestampWidth,
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                PlanCardGrid(
                  dateModified: formatReadableDate(
                    resolved?.dateModifiedSec ?? item.originalTimeSec,
                  ),
                  outputFile: filenameLimit == null
                      ? breakableFilename(item.targetName)
                      : limitFilename(item.targetName, filenameLimit),
                  mediaStoreId: resolved?.mediaStoreId?.toString() ?? 'unknown',
                  shareOrder: '${item.incomingOrder}',
                  outputFileWraps: filenameLimit == null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
