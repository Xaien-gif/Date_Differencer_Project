import '../zone1/collision_resolver.dart';
import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import '../zone1/timeline_calculator.dart';
import '../zone1/timeline_sorter.dart';
import 'bridge_models.dart';

/// Builds the Zone 1 dry-run plan from bridge items. No math here:
/// sorting/calculation/naming all stay in Zone 1. [exportFormat] only
/// changes target extensions + WEBP badges, never timeline math.
List<DryRunItem> buildPlan(
  List<ResolvedMediaItem> items,
  TimelineSettings s, {
  ExportFormat exportFormat = ExportFormat.jpg,
}) {
  final inputs = items
      .map((item) => MediaItemInput(
            incomingOrder: item.incomingOrder,
            uriString: item.uriString,
            originalName: item.originalName,
            dateModifiedSec: item.dateModifiedSec, anchorTimeSec: item.embeddedDateTimeOriginalSec,
            mediaStoreId: item.mediaStoreId,
            realFormatHint: item.realFormatHint,
            isAnimated: item.isAnimated,
            isVideo: item.isVideo,
          ))
      .toList();
  return CollisionResolver.resolve(
    TimelineCalculator.calculate(
      TimelineSorter.sort(inputs),
      settings: s,
      exportFormat: exportFormat,
    ),
    exportFormat: exportFormat,
  );
}
