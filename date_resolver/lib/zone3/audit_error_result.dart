import 'bridge_models.dart';

/// Synthesized all-failed [ExportResult] for a whole-batch bridge
/// failure (`PlatformException` from `exportItems`). Extracted (V2.4)
/// so `audit_screen.dart` stays under the 170-line cap.
ExportResult failedExportResult(List<ExportItemRequest> items, String code) {
  return ExportResult(
    succeededCount: 0,
    warningCount: 0,
    failedCount: items.length,
    fileLogs: items
        .map(
          (i) => ExportFileLog(
            originalName: i.originalName,
            targetName: i.targetName,
            status: 'failed',
            errorCode: code,
            reason: 'Export failed',
          ),
        )
        .toList(),
  );
}
