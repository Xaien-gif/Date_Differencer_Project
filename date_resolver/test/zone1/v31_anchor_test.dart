import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_calculator.dart';
import 'package:date_resolver/zone1/timeline_sorter.dart';

MediaItemInput _item({
  required int order,
  required int modified,
  int? anchor,
  int? id,
}) =>
    MediaItemInput(
      incomingOrder: order,
      uriString: 'content://media/$order',
      originalName: 'img_$order.jpg',
      dateModifiedSec: modified,
      anchorTimeSec: anchor,
      mediaStoreId: id,
    );

void main() {
  group('V3.1 effectiveTimeSec anchor', () {
    test('anchor wins, filesystem modified stays untouched', () {
      final item = _item(order: 0, modified: 9999, anchor: 1000);
      expect(item.effectiveTimeSec, 1000);
      expect(item.dateModifiedSec, 9999);
      expect(_item(order: 1, modified: 2000).effectiveTimeSec, 2000);
    });

    test('sorter orders by anchor instead of copied-today modified', () {
      final sorted = TimelineSorter.sort([
        _item(order: 0, modified: 100, anchor: 3000, id: 7),
        _item(order: 1, modified: 9000, anchor: 1000, id: 3),
        _item(order: 2, modified: 5000, id: 9),
      ]);
      expect(sorted.map((e) => e.incomingOrder), [1, 0, 2]);
    });

    test('same-anchor bursts still tie-break mediaStoreId then order', () {
      final sorted = TimelineSorter.sort([
        _item(order: 0, modified: 1, anchor: 1000, id: 20),
        _item(order: 1, modified: 2, anchor: 1000, id: 10),
        _item(order: 2, modified: 3, anchor: 1000, id: 10),
      ]);
      expect(sorted.map((e) => e.incomingOrder), [1, 2, 0]);
    });

    test('calculator uses anchor as originalTimeSec, falls back cleanly', () {
      final withAnchor = TimelineCalculator.calculate(TimelineSorter.sort([
        _item(order: 0, modified: 9999, anchor: 1000, id: 1),
        _item(order: 1, modified: 2000, id: 2),
      ]));
      expect(withAnchor.first.originalTimeSec, 1000);
      expect(withAnchor.last.originalTimeSec, 2000);

      final missing = TimelineCalculator.calculate([
        _item(order: 0, modified: 0),
      ]);
      expect(missing.first.originalTimeSec, 0);
      expect(missing.first.warningBadges, contains(WarningBadge.missingDateFallback));
    });
  });
}
