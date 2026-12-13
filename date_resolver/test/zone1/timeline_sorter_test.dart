import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_sorter.dart';

MediaItemInput _item({
  required int order,
  required int sec,
  int? id,
}) {
  return MediaItemInput(
    incomingOrder: order,
    uriString: 'content://media/$order',
    originalName: 'img_$order.jpg',
    dateModifiedSec: sec,
    mediaStoreId: id,
  );
}

void main() {
  group('TimelineSorter', () {
    test('sorts primarily by dateModifiedSec ASC', () {
      final input = [
        _item(order: 0, sec: 300, id: 1),
        _item(order: 1, sec: 100, id: 9),
        _item(order: 2, sec: 200, id: 5),
      ];
      final sorted = TimelineSorter.sort(input);
      expect(sorted.map((e) => e.dateModifiedSec), [100, 200, 300]);
      expect(input.map((e) => e.dateModifiedSec), [300, 100, 200]);
    });

    test('breaks same-second burst ties by mediaStoreId ASC', () {
      final input = [
        _item(order: 0, sec: 1700000000, id: 505),
        _item(order: 1, sec: 1700000000, id: 501),
        _item(order: 2, sec: 1700000000, id: 503),
      ];
      final sorted = TimelineSorter.sort(input);
      expect(sorted.map((e) => e.mediaStoreId), [501, 503, 505]);
    });

    test('falls back to incomingOrder ASC when mediaStoreId is missing', () {
      final input = [
        _item(order: 2, sec: 1700000000, id: null),
        _item(order: 0, sec: 1700000000, id: null),
        _item(order: 1, sec: 1700000000, id: null),
      ];
      final sorted = TimelineSorter.sort(input);
      expect(sorted.map((e) => e.incomingOrder), [0, 1, 2]);
    });

    test('uses incomingOrder ASC when one item lacks mediaStoreId', () {
      final input = [
        _item(order: 1, sec: 1700000000, id: 10),
        _item(order: 0, sec: 1700000000, id: null),
      ];
      final sorted = TimelineSorter.sort(input);
      expect(sorted.map((e) => e.incomingOrder), [0, 1]);
    });
  });
}
