import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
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
/// Layout (owner spec): `#1 • FileName: ...` middle-truncated on one line
/// on the left (display only, no copy icon); Detected pill beside it, or
/// below it when the name line is too long (adjusted 2026-12-15).
/// All detail rows share a fixed 130dp label column with left-aligned,
/// single-line values (`Dec 14, 2026 · 07:40:02 AM`). Row 1 names the real
/// winning source — V1's Zone 1 takes `originalTimeSec` from MediaStore
/// `dateModifiedSec`, so the label is `Source (MediaStore)`, not a faked
/// EXIF tag. Tapping the card opens the raw-fields bottom sheet.
class PlanCard extends StatelessWidget {
  final int index;
  final DryRunItem item;
  final ResolvedMediaItem? resolved;
  final TimelineSettings settings;

  const PlanCard({
    super.key,
    required this.index,
    required this.item,
    required this.resolved,
    required this.settings,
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
                // Wrap (owner adjustment 2026-12-15): Detected pill sits
                // beside the name when it fits, and drops below it when
                // the filename line is too long — never squeezed.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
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
                            text: 'FileName: ${middleTruncateFilename(item.originalName)}',
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                    PlanPill(
                      text: _detectedLabel(resolved),
                      bg: Colors.purple.shade100,
                      fg: Colors.purple.shade900,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                PlanRow(
                  'Source (MediaStore)',
                  formatReadableDate(item.originalTimeSec),
                ),
                PlanRow(
                  'Resolved time',
                  formatReadableDate(item.assignedTimeSec),
                  bold: true,
                  pillText: adjustment != 0
                      ? formatAdjustment(adjustment)
                      : null,
                ),
                const Divider(height: 16),
                PlanRow(
                  'Date modified',
                  formatReadableDate(
                    resolved?.dateModifiedSec ?? item.originalTimeSec,
                  ),
                ),
                PlanRow(
                  'Source MediaStore ID',
                  resolved?.mediaStoreId?.toString() ?? 'unknown',
                ),
                PlanRow('Share order', '${item.incomingOrder}'),
                PlanRow('Output file', middleTruncateFilename(item.targetName)),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: badges
                        .map(
                          (b) => Chip(
                            label: Text(b.labelFor(settings)),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Tap card for raw fields',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
