import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'audit_video_pill.dart';
import 'display_limits.dart';
import 'plan_detail_row.dart';
import 'plan_display_format.dart';

/// One compact Export Audit result card (extracted from
/// `audit_file_list.dart` so both files stay <= 170 lines). Lines:
/// 1) name + pills, 2) `From:` original, 3) timestamp. Filenames use
/// the SAME `limitFilename` helper as Home / Dry Run; Full (null) =
/// complete name via `breakableFilename`, wrapping not ellipsizing.
class AuditFileCard extends StatelessWidget {
  final int index;
  final String outputName;
  final String originalName;
  final String status;
  final DryRunItem? planItem;
  final String? reason;

  /// `DisplayLimits.filenameLimit` from Home/Dry Run. Null = Full.
  final int? filenameLimit;

  const AuditFileCard({
    super.key,
    required this.index,
    required this.outputName,
    required this.originalName,
    required this.status,
    this.planItem,
    this.reason,
    this.filenameLimit,
  });

  /// Preset/custom: stem-limited text. Full: complete name made
  /// breakable in the stem so it wraps without splitting `.jpg`/`.png`.
  String _shownName(String name) {
    if (filenameLimit == null || filenameLimit! <= 0) {
      return breakableFilename(name);
    }
    return limitFilename(name, filenameLimit);
  }

  @override
  Widget build(BuildContext context) {
    final warning = status == 'warning';
    final shift = planItem == null
        ? 0
        : planItem!.assignedTimeSec - planItem!.originalTimeSec;
    final full = filenameLimit == null || filenameLimit! <= 0;
    final fromText = 'From: ${_shownName(originalName)}';
    final resolvedText = planItem == null
        ? null
        : formatReadableDate(planItem!.assignedTimeSec);
    final icon = switch (status) {
      'success' => Icons.check_circle,
      'warning' => Icons.warning_amber,
      'waiting' => Icons.access_time,
      _ => Icons.cancel,
    };
    final iconColor = switch (status) {
      'success' => Colors.green.shade600,
      'warning' => Colors.orange.shade700,
      'waiting' => Colors.grey,
      _ => Colors.red.shade600,
    };
    final purpleBg = Colors.purple.shade100;
    final purpleFg = Colors.purple.shade900;
    const topStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlanPill(
              text: formatFinalNumber(index),
              bg: purpleBg,
              fg: purpleFg,
            ),
            const SizedBox(width: 8),
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Flexible name wraps (Full) beside the pill; the pill
                  // stays pinned at the row's right edge on line 1 —
                  // never pushed out or clipped by a long filename.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          _shownName(outputName),
                          maxLines: full ? null : 1,
                          overflow: full
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: topStyle,
                        ),
                      ),
                      if (shift != 0) ...[
                        const SizedBox(width: 6),
                        PlanPill(
                          text: formatAdjustment(shift),
                          bg: Colors.green.shade100,
                          fg: Colors.green.shade900,
                        ),
                      ],
                      if (planItem?.isVideo ?? false) ...[
                        const SizedBox(width: 6),
                        AuditVideoPill(realFormatHint: planItem!.realFormatHint, targetName: outputName),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    fromText,
                    maxLines: full ? null : 1,
                    overflow: full
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  if (resolvedText != null)
                    Text(
                      resolvedText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  if (reason != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      reason!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: warning
                            ? Colors.orange.shade800
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
