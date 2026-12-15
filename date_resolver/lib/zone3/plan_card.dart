import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_card_badges.dart';
import 'plan_card_grid.dart';
import 'plan_card_sheet.dart';
import 'plan_detail_row.dart';
import 'plan_display_format.dart';

/// One Dry Run preview card (Phase A, refined 2026-12-14).
///
/// Numbering (owner-locked): big `#1` = final resolved position in the
/// sorted plan; `incomingOrder` (share-list position) is shown small as
/// "Share order". MediaStore ID is Android's official save-order ID and the
/// same-second tie-breaker in Zone 1 sorting.
///
/// Layout (owner redesign 2026-12-15): `#1 · FileName: ...` (stem-limited
/// by Phase C, extension intact) on its own full line; Detected pill left
/// + warning badges right on line 2; divider; Original/Resolved time rows
/// with right-aligned single-line dates (pill wraps below when tight);
/// divider; two-column metadata grid (see `plan_card_grid.dart`). The
/// "Tap any card..." hint lives once in the screen subtitle, not per card.
/// The inspect sheet still names the real winning source honestly:
/// `Source (MediaStore)`. Tapping the card opens that bottom sheet.
///
/// Phase C: accepts optional [filenameLimit] (stem presets 5/7/10/15 +
/// manual + Full). Display only — never changes export.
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

  /// Sniffed source format pill. Output is always JPG in V1. The
  /// `webpToJpg` warning badge is not repeated as a chip (pill shows it).
  static String _detectedLabel(ResolvedMediaItem? resolved) {
    final hint = resolved?.realFormatHint?.trim().toUpperCase() ?? '';
    return hint.isEmpty ? 'Output: JPG' : 'Detected: $hint → Output: JPG';
  }

  @override
  Widget build(BuildContext context) {
    final adjustment = item.assignedTimeSec - item.originalTimeSec;
    // Drop `animated: false` noise: only real warning badges render, with
    // WEBP→JPG already covered by the Detected pill above.
    final badges = item.warningBadges
        .where((b) => b != WarningBadge.webpToJpg)
        .toList();
    final bigNumberStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Colors.purple.shade700,
    );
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
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Line 1 (owner redesign 2026-12-15): number + filename on
                // their own full-width line so nothing crowds the name.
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
                        text: 'FileName: ${limitFilename(item.originalName, filenameLimit)}',
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 7),
                // Line 2: Detected pill left, warning badges right; the
                // Wrap keeps them clean (wraps instead of overflowing).
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    PlanPill(
                      text: _detectedLabel(resolved),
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
                  formatReadableDate(item.originalTimeSec),
                ),
                const SizedBox(height: 6),
                PlanTimeRow(
                  'Resolved time',
                  formatReadableDate(item.assignedTimeSec),
                  bold: true,
                  pillText: adjustment != 0
                      ? formatAdjustment(adjustment)
                      : null,
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                PlanCardGrid(
                  dateModified: formatReadableDate(
                    resolved?.dateModifiedSec ?? item.originalTimeSec,
                  ),
                  outputFile: limitFilename(
                    item.targetName,
                    filenameLimit,
                  ),
                  mediaStoreId:
                      resolved?.mediaStoreId?.toString() ?? 'unknown',
                  shareOrder: '${item.incomingOrder}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
