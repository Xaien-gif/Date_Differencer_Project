import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'audit_file_card.dart';
import 'bridge_models.dart';
import 'display_limits.dart';

/// Compact Export Audit result list (owner redesign 2026-12-15).
/// Logs/requests/plan are parallel in export order, so index `i` joins
/// an output file to its original file and planned time shift.
/// Per-file cards live in `audit_file_card.dart`.
///
/// Filename display (owner fix 2026-12-15): only
/// `DisplayLimits.filenameLimit` is forwarded to the cards, formatted
/// with the same `limitFilename` helper as Home / Dry Run. The preview
/// limiter is deliberately NOT applied here: Export Audit always lists
/// every exported file, even when "Preview files" is set to 5/7/etc.
class AuditFileList extends StatelessWidget {
  final List<ExportFileLog> logs;
  final List<ExportItemRequest> requests;
  final List<DryRunItem> plan;

  /// Held by Home, passed via Dry Run → Audit. Only `filenameLimit`
  /// is read here; `previewLimit` never hides audit rows.
  final DisplayLimits displayLimits;

  const AuditFileList({
    super.key,
    required this.logs,
    required this.requests,
    this.plan = const [],
    this.displayLimits = const DisplayLimits(),
  });

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return ListView.separated(
        itemCount: requests.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => AuditFileCard(
          index: i,
          outputName: requests[i].targetName,
          originalName: requests[i].originalName,
          status: 'waiting',
          planItem: _planAt(i),
          filenameLimit: displayLimits.filenameLimit,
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
        return AuditFileCard(
          index: i,
          outputName: log.targetName,
          originalName: log.originalName,
          status: log.status,
          reason: reason.isEmpty ? null : reason,
          planItem: _planAt(i),
          filenameLimit: displayLimits.filenameLimit,
        );
      },
    );
  }

  DryRunItem? _planAt(int index) => index < plan.length ? plan[index] : null;
}
