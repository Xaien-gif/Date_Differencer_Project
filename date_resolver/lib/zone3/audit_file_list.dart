import 'package:material_ui/material_ui.dart';
import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'plan_detail_row.dart';
import 'plan_display_format.dart';

/// Compact Export Audit result cards (owner redesign 2026-12-15).
/// Logs/requests/plan are parallel in export order, so index `i` joins
/// an output file to its original file and planned time shift.
/// Card lines (owner adjustment 2026-12-15): 1) output name + shift pill
/// far right, 2) `From:` original name, 3) full resolved timestamp —
/// each on its own line so nothing is cut off on narrow phones.
class AuditFileList extends StatelessWidget {
  final List<ExportFileLog> logs;
  final List<ExportItemRequest> requests;
  final List<DryRunItem> plan;

  const AuditFileList({
    super.key,
    required this.logs,
    required this.requests,
    this.plan = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return ListView.separated(
        itemCount: requests.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _card(
          index: i,
          outputName: requests[i].targetName,
          originalName: requests[i].originalName,
          status: 'waiting',
          planItem: _planAt(i),
        ),
      );
    }
    return ListView.separated(
      itemCount: logs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final log = logs[i];
        final reason = [
          if (log.errorCode != null) log.errorCode!,
          if (log.reason != null) log.reason!,
        ].join(' • ');
        return _card(
          index: i,
          outputName: log.targetName,
          originalName: log.originalName,
          status: log.status,
          reason: reason.isEmpty ? null : reason,
          planItem: _planAt(i),
        );
      },
    );
  }

  DryRunItem? _planAt(int index) => index < plan.length ? plan[index] : null;

  Widget _card({
    required int index,
    required String outputName,
    required String originalName,
    required String status,
    required DryRunItem? planItem,
    String? reason,
  }) {
    final warning = status == 'warning';
    final shift = planItem == null
        ? 0
        : planItem.assignedTimeSec - planItem.originalTimeSec;
    final fromText = 'From: ${middleTruncateFilename(originalName)}';
    final resolvedText = planItem == null
        ? null
        : formatReadableDate(planItem.assignedTimeSec);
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
            PlanPill(text: formatFinalNumber(index), bg: purpleBg, fg: purpleFg),
            const SizedBox(width: 8),
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          middleTruncateFilename(outputName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    fromText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                  ),
                  if (resolvedText != null)
                    Text(
                      resolvedText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                    ),
                  if (reason != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      reason,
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
