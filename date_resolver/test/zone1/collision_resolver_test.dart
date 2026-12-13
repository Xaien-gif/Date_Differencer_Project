import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/collision_resolver.dart';
import 'package:date_resolver/zone1/media_item_model.dart';

DryRunItem _dryItem({
  required int order,
  required String originalName,
  List<WarningBadge> badges = const [],
}) {
  return DryRunItem(
    incomingOrder: order,
    uriString: 'content://media/$order',
    originalName: originalName,
    targetName: originalName,
    originalTimeSec: 1700000000 + order,
    assignedTimeSec: 1700000000 + order,
    warningBadges: badges,
  );
}

void main() {
  group('CollisionResolver.toJpgBaseName', () {
    test('normalizes various image extensions and extensionless names to .jpg',
        () {
      expect(CollisionResolver.toJpgBaseName('photo.png'), 'photo.jpg');
      expect(CollisionResolver.toJpgBaseName('photo.WEBP'), 'photo.jpg');
      expect(CollisionResolver.toJpgBaseName('trip.day1.heic'), 'trip.day1.jpg');
      expect(CollisionResolver.toJpgBaseName('IMG_001'), 'IMG_001.jpg');
      expect(CollisionResolver.toJpgBaseName('   '), 'image.jpg');
    });
  });

  group('CollisionResolver.resolve', () {
    test('renames post-conversion .jpg duplicates with _1, _2 suffixes', () {
      final items = [
        _dryItem(order: 0, originalName: 'photo.png'),
        _dryItem(order: 1, originalName: 'photo.jpg'),
        _dryItem(
          order: 2,
          originalName: 'photo.webp',
          badges: [WarningBadge.webpToJpg],
        ),
      ];

      final resolved = CollisionResolver.resolve(items);
      expect(resolved.map((e) => e.targetName), [
        'photo.jpg',
        'photo_1.jpg',
        'photo_2.jpg',
      ]);
      expect(resolved[0].warningBadges, isEmpty);
      expect(resolved[1].warningBadges, [WarningBadge.collisionRename]);
      expect(resolved[2].warningBadges, [
        WarningBadge.webpToJpg,
        WarningBadge.collisionRename,
      ]);
    });

    test('treats filenames case-insensitively when detecting collisions', () {
      final items = [
        _dryItem(order: 0, originalName: 'Photo.jpg'),
        _dryItem(order: 1, originalName: 'photo.png'),
      ];

      final resolved = CollisionResolver.resolve(items);
      expect(resolved.map((e) => e.targetName), ['Photo.jpg', 'photo_1.jpg']);
      expect(resolved[0].warningBadges, isEmpty);
      expect(resolved[1].warningBadges, [WarningBadge.collisionRename]);
    });

    test('avoids colliding with already-assigned suffixed names', () {
      final items = [
        _dryItem(order: 0, originalName: 'photo.png'),
        _dryItem(order: 1, originalName: 'photo.jpg'),
        _dryItem(order: 2, originalName: 'photo_1.webp'),
      ];

      final resolved = CollisionResolver.resolve(items);
      expect(resolved.map((e) => e.targetName), [
        'photo.jpg',
        'photo_1.jpg',
        'photo_1_1.jpg',
      ]);
      expect(resolved[2].warningBadges, [WarningBadge.collisionRename]);
    });
  });
}
