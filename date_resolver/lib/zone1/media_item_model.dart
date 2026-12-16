/// Immutable Zone 1 data models, timeline presets, and warning badges.
enum WarningBadge {
  stepOffset,
  batchGap,
  collisionRename,
  webpToJpg,
  webpToPng,
  webpExifWarning,
  animatedFirstFrame,
  selfHealedBatch,
  missingDateFallback;

  /// Returns a human-readable badge label for the active [settings].
  String labelFor(TimelineSettings settings) {
    switch (this) {
      case WarningBadge.stepOffset:
        return '+${settings.stepOffsetSec}s Step';
      case WarningBadge.batchGap:
        return '+${_formatGap(settings.batchGapSec)} Batch Gap';
      case WarningBadge.collisionRename:
        return 'Collision Rename';
      case WarningBadge.webpToJpg:
        return 'WEBP → JPG';
      case WarningBadge.webpToPng:
        return 'WEBP → PNG';
      case WarningBadge.webpExifWarning:
        return 'WEBP EXIF Warning';
      case WarningBadge.animatedFirstFrame:
        return 'Animated First-Frame';
      case WarningBadge.selfHealedBatch:
        return 'Self-Healed Batch';
      case WarningBadge.missingDateFallback:
        return 'Missing Date Fallback';
    }
  }

  static String _formatGap(int seconds) {
    if (seconds > 0 && seconds % 60 == 0) {
      return '${seconds ~/ 60}m';
    }
    return '${seconds}s';
  }
}

/// Timeline reconstruction settings with locked V1 defaults.
class TimelineSettings {
  static const List<int> stepOffsetPresetsSec = [1, 2, 3, 7, 10];
  static const List<int> sessionPausePresetsSec = [10, 20, 30, 40, 50, 60];
  static const List<int> batchGapPresetsSec = [0, 60, 120, 180, 300, 420, 600];

  final int stepOffsetSec;
  final int sessionPauseThresholdSec;
  final int batchGapSec;

  const TimelineSettings({
    this.stepOffsetSec = 1,
    this.sessionPauseThresholdSec = 30,
    this.batchGapSec = 180,
  });
}

/// Resolved input clue passed from Zone 2/3 into Zone 1.
class MediaItemInput {
  final int incomingOrder;
  final String uriString;
  final String originalName;
  final int dateModifiedSec;
  final int? anchorTimeSec;
  final int? mediaStoreId;
  final String? realFormatHint;
  final bool isAnimated;
  final bool isVideo;

  const MediaItemInput({
    required this.incomingOrder,
    required this.uriString,
    required this.originalName,
    required this.dateModifiedSec,
    this.anchorTimeSec,
    this.mediaStoreId,
    this.realFormatHint,
    this.isAnimated = false,
    this.isVideo = false,
  });

  /// Winning timeline time: embedded anchor when present, else the
  /// untouched filesystem/MediaStore modified time.
  int get effectiveTimeSec => anchorTimeSec ?? dateModifiedSec;
}

/// Dry Run output item produced by Zone 1 for preview and export approval.
class DryRunItem {
  final int incomingOrder;
  final String uriString;
  final String originalName;
  final String targetName;
  final int originalTimeSec;
  final int assignedTimeSec;
  final List<WarningBadge> warningBadges;
  final String? realFormatHint;
  final bool isVideo;

  const DryRunItem({
    required this.incomingOrder,
    required this.uriString,
    required this.originalName,
    required this.targetName,
    required this.originalTimeSec,
    required this.assignedTimeSec,
    this.warningBadges = const [],
    this.realFormatHint,
    this.isVideo = false,
  });

  DryRunItem copyWith({
    String? targetName,
    int? assignedTimeSec,
    List<WarningBadge>? warningBadges,
    String? realFormatHint,
    bool? isVideo,
  }) {
    return DryRunItem(
      incomingOrder: incomingOrder,
      uriString: uriString,
      originalName: originalName,
      targetName: targetName ?? this.targetName,
      originalTimeSec: originalTimeSec,
      assignedTimeSec: assignedTimeSec ?? this.assignedTimeSec,
      warningBadges: List.unmodifiable(warningBadges ?? this.warningBadges),
      realFormatHint: realFormatHint ?? this.realFormatHint,
      isVideo: isVideo ?? this.isVideo,
    );
  }
}
