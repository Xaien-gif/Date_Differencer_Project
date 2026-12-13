import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/collision_resolver.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_calculator.dart';
import 'package:date_resolver/zone1/timeline_sorter.dart';

void main() {
  test('Zone 1 full pipeline handles mixed batch deterministically', () {
    const anchor = 1700000000;
    const threeAm = 10800;

    final inputs = <MediaItemInput>[
      // Burst of 51 items at 03:00:00 (with two out-of-order IDs at start).
      const MediaItemInput(
        incomingOrder: 0,
        uriString: 'content://media/200',
        originalName: 'photo.png',
        dateModifiedSec: threeAm,
        mediaStoreId: 200,
      ),
      const MediaItemInput(
        incomingOrder: 1,
        uriString: 'content://media/100',
        originalName: 'photo.jpg',
        dateModifiedSec: threeAm,
        mediaStoreId: 100,
        realFormatHint: 'WEBP',
        isAnimated: true,
      ),
      for (var i = 2; i < 51; i++)
        MediaItemInput(
          incomingOrder: i,
          uriString: 'content://media/${300 + i}',
          originalName: 'burst_$i.jpg',
          dateModifiedSec: threeAm,
          mediaStoreId: 300 + i,
        ),
      // Session 2 item at 03:00:30 -> collides with 03:00:50 -> jumps to 03:03:50.
      const MediaItemInput(
        incomingOrder: 51,
        uriString: 'content://media/999',
        originalName: 'photo.webp',
        dateModifiedSec: threeAm + 30,
        mediaStoreId: 999,
        realFormatHint: 'WEBP',
      ),
    ];

    final sorted = TimelineSorter.sort(inputs);
    final timed = TimelineCalculator.calculate(
      sorted,
      fallbackAnchorSec: anchor,
    );
    final plan = CollisionResolver.resolve(timed);

    expect(plan.length, 52);
    // Burst tie-break put mediaStoreId 100 before 200.
    expect(plan[0].mediaStoreIdCheck(100), isTrue);
    expect(plan[0].targetName, 'photo.jpg');
    expect(plan[0].assignedTimeSec, threeAm);
    expect(
      plan[0].warningBadges,
      containsAll([WarningBadge.webpToJpg, WarningBadge.animatedFirstFrame]),
    );

    expect(plan[1].targetName, 'photo_1.jpg');
    expect(plan[1].assignedTimeSec, threeAm + 1);
    expect(
      plan[1].warningBadges,
      containsAll([WarningBadge.stepOffset, WarningBadge.collisionRename]),
    );

    expect(plan[50].assignedTimeSec, threeAm + 50);
    expect(plan[51].assignedTimeSec, threeAm + 230); // 03:03:50
    expect(plan[51].targetName, 'photo_2.jpg');
    expect(
      plan[51].warningBadges,
      containsAll([
        WarningBadge.batchGap,
        WarningBadge.selfHealedBatch,
        WarningBadge.webpToJpg,
        WarningBadge.collisionRename,
      ]),
    );
  });
}

extension on DryRunItem {
  bool mediaStoreIdCheck(int expectedId) => uriString.endsWith('/$expectedId');
}
