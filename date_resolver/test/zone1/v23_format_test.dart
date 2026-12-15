import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/collision_resolver.dart';
import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_calculator.dart';

MediaItemInput _clue({
  required int order,
  required int sec,
  required String name,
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

DryRunItem _dry({
  required int order,
  required String originalName,
  String? hint,
}) {
  return DryRunItem(
    incomingOrder: order,
    uriString: 'content://media/$order',
    originalName: originalName,
    targetName: originalName,
    originalTimeSec: 1700000000 + order,
    assignedTimeSec: 1700000000 + order,
    realFormatHint: hint,
  );
}

void main() {
  group('ExportFormat.fromWire (missing/unknown = JPG, V1 default)', () {
    test('parses known wire names and falls back safely', () {
      expect(ExportFormat.fromWire('jpg'), ExportFormat.jpg);
      expect(ExportFormat.fromWire('PNG'), ExportFormat.png);
      expect(ExportFormat.fromWire('keepOriginal'), ExportFormat.keepOriginal);
      expect(ExportFormat.fromWire('keep_original'), ExportFormat.keepOriginal);
      expect(ExportFormat.fromWire(null), ExportFormat.jpg);
      expect(ExportFormat.fromWire('tiff'), ExportFormat.jpg);
      expect(ExportFormat.jpg.wireName, 'jpg');
      expect(ExportFormat.png.wireName, 'png');
      expect(ExportFormat.keepOriginal.wireName, 'keepOriginal');
    });
  });

  group('targetExtension', () {
    test('jpg/png are fixed; keep-original trusts the sniffed hint first', () {
      expect(
        targetExtension(format: ExportFormat.jpg, originalName: 'a.png'),
        '.jpg',
      );
      expect(
        targetExtension(format: ExportFormat.png, originalName: 'a.jpg'),
        '.png',
      );
      // Misnamed WEBP called .jpg stays .webp in keep-original mode.
      expect(
        targetExtension(
          format: ExportFormat.keepOriginal,
          realFormatHint: 'WEBP',
          originalName: 'sticker.jpg',
        ),
        '.webp',
      );
      // No usable hint: fall back to the known name extension.
      expect(
        targetExtension(
          format: ExportFormat.keepOriginal,
          originalName: 'photo.PNG',
        ),
        '.png',
      );
      expect(
        targetExtension(
          format: ExportFormat.keepOriginal,
          originalName: 'noext',
        ),
        '.jpg',
      );
    });
  });

  group('CollisionResolver with export format', () {
    test('PNG mode renames to .png and suffixes collisions as .png', () {
      final resolved = CollisionResolver.resolve(
        [_dry(order: 0, originalName: 'photo.jpg'), _dry(order: 1, originalName: 'photo.png')],
        exportFormat: ExportFormat.png,
      );
      expect(resolved.map((e) => e.targetName), ['photo.png', 'photo_1.png']);
      expect(resolved[1].warningBadges, [WarningBadge.collisionRename]);
    });

    test('keep-original uses sniffed extension per item (misnamed WEBP)', () {
      final resolved = CollisionResolver.resolve(
        [_dry(order: 0, originalName: 'sticker.jpg', hint: 'WEBP')],
        exportFormat: ExportFormat.keepOriginal,
      );
      expect(resolved.single.targetName, 'sticker.webp');
    });
  });

  group('TimelineCalculator WEBP badges follow the chosen format', () {
    final webp = _clue(
      order: 0,
      sec: 1000,
      name: 'sticker.jpg',
      formatHint: 'WEBP',
      animated: true,
    );

    test('JPG (default): WEBP → JPG + Animated First-Frame', () {
      final result = TimelineCalculator.calculate([webp]);
      expect(result.single.warningBadges, [
        WarningBadge.webpToJpg,
        WarningBadge.animatedFirstFrame,
      ]);
      expect(result.single.realFormatHint, 'WEBP');
    });

    test('PNG: WEBP → PNG + Animated First-Frame', () {
      final result = TimelineCalculator.calculate(
        [webp],
        exportFormat: ExportFormat.png,
      );
      expect(result.single.warningBadges, [
        WarningBadge.webpToPng,
        WarningBadge.animatedFirstFrame,
      ]);
    });

    test('Keep Original: WEBP EXIF Warning only (bytes preserved)', () {
      final result = TimelineCalculator.calculate(
        [webp],
        exportFormat: ExportFormat.keepOriginal,
      );
      expect(result.single.warningBadges, [WarningBadge.webpExifWarning]);
    });

    test('non-WEBP keep-original gets no format badges', () {
      final result = TimelineCalculator.calculate(
        [_clue(order: 0, sec: 1000, name: 'a.jpg', formatHint: 'JPG')],
        exportFormat: ExportFormat.keepOriginal,
      );
      expect(result.single.warningBadges, isEmpty);
    });
  });

  test('new badge labels read WEBP → PNG / WEBP EXIF Warning', () {
    const settings = TimelineSettings();
    expect(WarningBadge.webpToPng.labelFor(settings), 'WEBP → PNG');
    expect(
      WarningBadge.webpExifWarning.labelFor(settings),
      'WEBP EXIF Warning',
    );
  });
}
