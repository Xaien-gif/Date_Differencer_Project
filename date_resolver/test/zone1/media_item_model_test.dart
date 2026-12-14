import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/media_item_model.dart';

void main() {
  group('TimelineSettings', () {
    test('uses V1 locked default presets', () {
      const settings = TimelineSettings();
      expect(settings.stepOffsetSec, 1);
      expect(settings.sessionPauseThresholdSec, 30);
      expect(settings.batchGapSec, 180);
    });
  });

  group('WarningBadge labels', () {
    test('formats default step and batch gap badges', () {
      const settings = TimelineSettings();
      expect(WarningBadge.stepOffset.labelFor(settings), '+1s Step');
      expect(WarningBadge.batchGap.labelFor(settings), '+3m Batch Gap');
      expect(
        WarningBadge.collisionRename.labelFor(settings),
        'Collision Rename',
      );
      expect(WarningBadge.webpToJpg.labelFor(settings), 'WEBP → JPG');
      expect(
        WarningBadge.animatedFirstFrame.labelFor(settings),
        'Animated First-Frame',
      );
      expect(
        WarningBadge.selfHealedBatch.labelFor(settings),
        'Self-Healed Batch',
      );
      expect(
        WarningBadge.missingDateFallback.labelFor(settings),
        'Missing Date Fallback',
      );
    });

    test('formats custom step and batch gap presets dynamically', () {
      const settings = TimelineSettings(stepOffsetSec: 5, batchGapSec: 600);
      expect(WarningBadge.stepOffset.labelFor(settings), '+5s Step');
      expect(WarningBadge.batchGap.labelFor(settings), '+10m Batch Gap');
    });
  });

  group('MediaItemInput and DryRunItem', () {
    test('MediaItemInput defaults optional Zone 2 clues safely', () {
      const input = MediaItemInput(
        incomingOrder: 0,
        uriString: 'content://media/external/images/media/42',
        originalName: 'IMG_001.jpg',
        dateModifiedSec: 1700000000,
      );
      expect(input.mediaStoreId, isNull);
      expect(input.realFormatHint, isNull);
      expect(input.isAnimated, isFalse);
    });

    test('DryRunItem copyWith updates targetName and badges cleanly', () {
      const item = DryRunItem(
        incomingOrder: 1,
        uriString: 'content://test/1',
        originalName: 'photo.webp',
        targetName: 'photo.webp',
        originalTimeSec: 100,
        assignedTimeSec: 101,
        warningBadges: [WarningBadge.webpToJpg],
      );
      final updated = item.copyWith(
        targetName: 'photo_1.jpg',
        warningBadges: [...item.warningBadges, WarningBadge.collisionRename],
      );
      expect(updated.targetName, 'photo_1.jpg');
      expect(updated.warningBadges, [
        WarningBadge.webpToJpg,
        WarningBadge.collisionRename,
      ]);
      expect(item.targetName, 'photo.webp');
    });
  });
}
