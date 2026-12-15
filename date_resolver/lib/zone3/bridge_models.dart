// Typed data contracts for the Zone 2 <-> Zone 3 MethodChannel bridge.
// These mirror the fixed shapes in ARCHITECTURE.md section 3.

/// Resolved media item returned by Zone 2's `getPendingSharedItems`.
class ResolvedMediaItem {
  final int incomingOrder;
  final String uriString;
  final String originalName;
  final int dateModifiedSec;
  final int? mediaStoreId;
  final String? realFormatHint;
  final bool isAnimated;

  const ResolvedMediaItem({
    required this.incomingOrder,
    required this.uriString,
    required this.originalName,
    required this.dateModifiedSec,
    this.mediaStoreId,
    this.realFormatHint,
    this.isAnimated = false,
  });

  factory ResolvedMediaItem.fromMap(Map<String, dynamic> m) => ResolvedMediaItem(
        incomingOrder: (m['incomingOrder'] as num).toInt(),
        uriString: m['uriString'] as String,
        originalName: m['originalName'] as String,
        dateModifiedSec: (m['dateModifiedSec'] as num).toInt(),
        mediaStoreId: (m['mediaStoreId'] as num?)?.toInt(),
        realFormatHint: m['realFormatHint'] as String?,
        isAnimated: (m['isAnimated'] as bool?) ?? false,
      );
}

/// A single item in an approved export request sent to Zone 2.
class ExportItemRequest {
  final String uriString;
  final String originalName;
  final String targetName;
  final int assignedTimeSec;

  /// V2.2: when true, Zone 2 copies any GPS EXIF present on the source.
  /// Defaults to false (V1 privacy default: GPS stripped).
  final bool preserveGps;

  const ExportItemRequest({
    required this.uriString,
    required this.originalName,
    required this.targetName,
    required this.assignedTimeSec,
    this.preserveGps = false,
  });

  Map<String, Object?> toMap() => {
    'uriString': uriString,
    'originalName': originalName,
    'targetName': targetName,
    'assignedTimeSec': assignedTimeSec,
    'preserveGps': preserveGps,
  };
}

/// Per-file audit entry returned by Zone 2's `exportItems`.
class ExportFileLog {
  final String originalName;
  final String targetName;
  final String status;
  final String? errorCode;
  final String? reason;

  const ExportFileLog({
    required this.originalName,
    required this.targetName,
    required this.status,
    this.errorCode,
    this.reason,
  });

  factory ExportFileLog.fromMap(Map<String, dynamic> m) => ExportFileLog(
        originalName: m['originalName'] as String? ?? '',
        targetName: m['targetName'] as String? ?? '',
        status: m['status'] as String? ?? 'unknown',
        errorCode: m['errorCode'] as String?,
        reason: m['reason'] as String?,
      );
}

/// Batch export result returned by Zone 2's `exportItems`.
class ExportResult {
  final int succeededCount;
  final int warningCount;
  final int failedCount;
  final List<ExportFileLog> fileLogs;

  const ExportResult({
    required this.succeededCount,
    required this.warningCount,
    required this.failedCount,
    required this.fileLogs,
  });

  factory ExportResult.fromMap(Map<String, dynamic> m) => ExportResult(
        succeededCount: (m['succeededCount'] as num?)?.toInt() ?? 0,
        warningCount: (m['warningCount'] as num?)?.toInt() ?? 0,
        failedCount: (m['failedCount'] as num?)?.toInt() ?? 0,
        fileLogs: (m['fileLogs'] as List?)
                ?.map((e) => ExportFileLog.fromMap(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}

/// Progress event emitted by Zone 2 during export.
class ExportProgress {
  final int current;
  final int total;
  const ExportProgress({required this.current, required this.total});
}
