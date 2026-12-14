import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_calculator.dart';

MediaItemInput _clue({
  required int order,
  required int sec,
  String name = 'img.jpg',
  String? formatHint,
  bool animated = false,
}) {
  return MediaItemInput(
    incomingOrder: order,
    uriString: 'content://media/$order',
    originalName: name,
    dateModifiedSec: sec,
    realFormatHint: formatHint,
    isAnimated: animated,
  );
}

void main() {
  const anchor = 1700000000;

  group('TimelineCalculator', () {
    test('returns empty list for empty input', () {
      expect(TimelineCalculator.calculate(const []), isEmpty);
    });

    test('uses fallback anchor and badge when original timestamp <= 0', () {
      final result = TimelineCalculator.calculate(
        [
          _clue(order: 0, sec: 0, name: 'a.jpg'),
          _clue(order: 1, sec: 0, name: 'b.jpg'),
        ],
        fallbackAnchorSec: anchor,
      );
      expect(result[0].assignedTimeSec, anchor);
      expect(result[0].warningBadges, [WarningBadge.missingDateFallback]);
      expect(result[1].assignedTimeSec, anchor + 1);
      expect(
        result[1].warningBadges,
        containsAll([WarningBadge.missingDateFallback, WarningBadge.stepOffset]),
      );
    });

    test('steps same-second burst items without stepping spaced items', () {
      const base = 10800; // 03:00:00
      final result = TimelineCalculator.calculate([
        _clue(order: 0, sec: base),
        _clue(order: 1, sec: base),
        _clue(order: 2, sec: base + 5), // gap 5s < 30s, same session, no step
      ]);
      expect(result.map((e) => e.assignedTimeSec), [base, base + 1, base + 5]);
      expect(result[0].warningBadges, isEmpty);
      expect(result[1].warningBadges, [WarningBadge.stepOffset]);
      expect(result[2].warningBadges, isEmpty);
    });

    test('jumps 3:00:50 + 3:00:30 to 3:03:50 using Batch Gap', () {
      const threeAm = 10800; // 03:00:00
      final burst = List<MediaItemInput>.generate(
        51,
        (i) => _clue(order: i, sec: threeAm),
      );
      final afterPause = _clue(order: 51, sec: threeAm + 30); // 03:00:30
      final result = TimelineCalculator.calculate([...burst, afterPause]);

      expect(result[50].assignedTimeSec, threeAm + 50); // 03:00:50
      expect(result[51].assignedTimeSec, threeAm + 230); // 03:03:50
      expect(
        result[51].warningBadges,
        containsAll([WarningBadge.batchGap, WarningBadge.selfHealedBatch]),
      );
    });

    test('respects batchGapSec = 0 (Off) without applying batch jump', () {
      const threeAm = 10800;
      final burstWithOff = [
        ...List.generate(20, (i) => _clue(order: i, sec: threeAm)),
        _clue(order: 20, sec: threeAm + 15),
      ];
      const offSettings = TimelineSettings(batchGapSec: 0, sessionPauseThresholdSec: 15);
      final offResult = TimelineCalculator.calculate(
        burstWithOff,
        settings: offSettings,
      );
      expect(offResult.last.assignedTimeSec, threeAm + 15);
      expect(offResult.last.warningBadges, isEmpty);
    });

    test('attaches WEBP and Animated First-Frame badges from input clues', () {
      final result = TimelineCalculator.calculate([
        _clue(
          order: 0,
          sec: 1000,
          name: 'sticker.jpg',
          formatHint: 'WEBP',
          animated: true,
        ),
      ]);
      expect(
        result.single.warningBadges,
        containsAll([WarningBadge.webpToJpg, WarningBadge.animatedFirstFrame]),
      );
    });
  });
}
