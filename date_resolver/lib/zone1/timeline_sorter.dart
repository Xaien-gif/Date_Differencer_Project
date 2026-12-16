import 'media_item_model.dart';

/// Deterministic sorter for incoming Zone 1 media clues.
class TimelineSorter {
  const TimelineSorter._();

  /// Returns a new list sorted by:
  /// 1. `dateModifiedSec` ascending
  /// 2. `mediaStoreId` ascending (only when timestamps match and both IDs exist)
  /// 3. `incomingOrder` ascending
  static List<MediaItemInput> sort(List<MediaItemInput> items) {
    final copy = List<MediaItemInput>.of(items);
    copy.sort(_compare);
    return copy;
  }

  static int _compare(MediaItemInput a, MediaItemInput b) {
    final dateCmp = a.effectiveTimeSec.compareTo(b.effectiveTimeSec);
    if (dateCmp != 0) return dateCmp;

    if (a.mediaStoreId != null && b.mediaStoreId != null) {
      final idCmp = a.mediaStoreId!.compareTo(b.mediaStoreId!);
      if (idCmp != 0) return idCmp;
    }

    return a.incomingOrder.compareTo(b.incomingOrder);
  }
}
