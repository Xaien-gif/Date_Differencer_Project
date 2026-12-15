import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_card_badges.dart';
import 'plan_card_grid.dart';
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

  /// Sniffed→output format pill (V2.3: any export format). Conversion
  /// badges are not repeated as chips (pill shows them); the WEBP EXIF
  /// warning badge stays visible.
  static String _detectedLabel(DryRunItem item, ResolvedMediaItem? resolved) {
    return detectedOutputLabel(
      realFormatHint: item.realFormatHint ?? resolved?.realFormatHint,
      targetName: item.targetName,
      isVideo: item.isVideo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final adjustment = item.assignedTimeSec - item.originalTimeSec;
    // Conversion already covered by the Detected pill; drop those
    // badges. The WEBP EXIF warning is NOT covered by the pill — shown.
    final badges = item.warningBadges
        .where((b) => b != WarningBadge.webpToJpg && b != WarningBadge.webpToPng)
        .toList();
    final bigNumberStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Colors.purple.shade700,
    );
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
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatFinalNumber(index),
                        style: bigNumberStyle,
                      ),
                      const TextSpan(
                        text: ' · ',
                        style: TextStyle(color: Colors.grey),
                      ),
                      TextSpan(
                        text:
                            'FileName: ${filenameLimit == null ? breakableFilename(item.originalName) : limitFilename(item.originalName, filenameLimit)}',
                      ),
                    ],
                  ),
                  maxLines: filenameLimit == null ? null : 1,
                  overflow: filenameLimit == null
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 7),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    PlanPill(
                      text: _detectedLabel(item, resolved),
                      bg: Colors.purple.shade100,
                      fg: Colors.purple.shade900,
                    ),
                    if (badges.isNotEmpty)
                      PlanCardBadges(badges: badges, settings: settings),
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
