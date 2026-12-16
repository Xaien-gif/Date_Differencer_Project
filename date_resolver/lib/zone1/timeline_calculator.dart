import 'export_format.dart';
import 'media_item_model.dart';

/// Pure timeline math engine implementing the Zone 1 reconstruction formula.
class TimelineCalculator {
  const TimelineCalculator._();

  /// Computes Dry Run timestamps and timeline/format warning badges from
  /// deterministically [sortedItems].
  static List<DryRunItem> calculate(
    List<MediaItemInput> sortedItems, {
    TimelineSettings settings = const TimelineSettings(),
    int? fallbackAnchorSec,
    ExportFormat exportFormat = ExportFormat.jpg,
  }) {
    if (sortedItems.isEmpty) return const [];

    final anchorSec =
        fallbackAnchorSec ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000);
    final results = <DryRunItem>[];

    var lastAssignedTime = 0;
    var previousOriginalTime = 0;

    for (var i = 0; i < sortedItems.length; i++) {
      final item = sortedItems[i];
      final currentOriginalTime = item.effectiveTimeSec;
      final badges = _baseFormatBadges(item, exportFormat);

      if (currentOriginalTime <= 0) {
        badges.add(WarningBadge.missingDateFallback);
      }

      final int assignedTime;
      if (i == 0) {
        assignedTime =
            currentOriginalTime <= 0 ? anchorSec : currentOriginalTime;
      } else {
        assignedTime = _calculateNextTimestamp(
          currentOriginalTime: currentOriginalTime,
          previousOriginalTime: previousOriginalTime,
          lastAssignedTime: lastAssignedTime,
          anchorSec: anchorSec,
          settings: settings,
          badges: badges,
        );
      }

      lastAssignedTime = assignedTime;
      previousOriginalTime = currentOriginalTime;

      results.add(
        DryRunItem(
          incomingOrder: item.incomingOrder,
          uriString: item.uriString,
          originalName: item.originalName,
          targetName: item.originalName,
          originalTimeSec: currentOriginalTime,
          assignedTimeSec: assignedTime,
          warningBadges: List.unmodifiable(badges),
          realFormatHint: item.realFormatHint,
          isVideo: item.isVideo,
        ),
      );
    }

    return List.unmodifiable(results);
  }

  static int _calculateNextTimestamp({
    required int currentOriginalTime,
    required int previousOriginalTime,
    required int lastAssignedTime,
    required int anchorSec,
    required TimelineSettings settings,
    required List<WarningBadge> badges,
  }) {
    final realGap = currentOriginalTime - previousOriginalTime;

    if (realGap < settings.sessionPauseThresholdSec) {
      final stepped = lastAssignedTime + settings.stepOffsetSec;
      final assigned =
          currentOriginalTime > stepped ? currentOriginalTime : stepped;
      if (assigned > currentOriginalTime) {
        badges.add(WarningBadge.stepOffset);
      }
      return assigned;
    }

    if (currentOriginalTime <= lastAssignedTime && settings.batchGapSec > 0) {
      badges.add(WarningBadge.batchGap);
      badges.add(WarningBadge.selfHealedBatch);
      return lastAssignedTime + settings.batchGapSec;
    }

    return currentOriginalTime <= 0 ? anchorSec : currentOriginalTime;
  }

  static List<WarningBadge> _baseFormatBadges(
    MediaItemInput item,
    ExportFormat exportFormat,
  ) {
    final badges = <WarningBadge>[];
    if (item.isVideo) return badges; // videos: no image format badges
    if (item.realFormatHint?.trim().toUpperCase() == 'WEBP') {
      // Conversion badges only when the format actually changes; keeping
      // WEBP warns honestly that platforms may drop its EXIF metadata.
      switch (exportFormat) {
        case ExportFormat.jpg:
          badges.add(WarningBadge.webpToJpg);
        case ExportFormat.png:
          badges.add(WarningBadge.webpToPng);
        case ExportFormat.keepOriginal:
          badges.add(WarningBadge.webpExifWarning);
      }
    }
    // Keep-original preserves source bytes (Zone 2 byte-copy fallback), so
    // no first-frame loss is expected there.
    if (item.isAnimated && exportFormat != ExportFormat.keepOriginal) {
      badges.add(WarningBadge.animatedFirstFrame);
    }
    return badges;
  }
}
