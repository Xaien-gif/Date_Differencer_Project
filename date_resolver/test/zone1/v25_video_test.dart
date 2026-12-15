// V2.5 Part 2 Zone 1: video flag propagation + extension preservation.
import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/collision_resolver.dart';
import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone1/timeline_calculator.dart';

MediaItemInput videoClue(int order, String name, {String? hint, bool animated = false}) =>
    MediaItemInput(
      incomingOrder: order,
      uriString: 'content://media/$order',
      originalName: name,
      dateModifiedSec: 1700000000 + order * 100,
      realFormatHint: hint,
      isAnimated: animated,
      isVideo: true,
    );

void main() {
  group('video extensions (hint + name)', () {
    test('extensionForFormatHint knows video containers', () {
      expect(extensionForFormatHint('MP4'), '.mp4');
      expect(extensionForFormatHint('mov'), '.mov');
      expect(extensionForFormatHint('WEBM'), '.webm');
      expect(extensionForFormatHint('MKV'), '.mkv');
      expect(extensionForFormatHint('3GP'), '.3gp');
      expect(extensionForFormatHint('AVI'), '.avi');
      expect(extensionForFormatHint('JPG'), '.jpg');
    });

    test('knownExtensionOfName keeps video extensions', () {
      expect(knownExtensionOfName('clip.MP4'), '.mp4');
      expect(knownExtensionOfName('/sdcard/Movies/clips.mov'), '.mov');
      expect(knownExtensionOfName('a.webm'), '.webm');
      expect(knownExtensionOfName('photo.jpg'), '.jpg');
    });
  });

  group('targetExtension for videos ignores the image format choice', () {
    test('hint wins, then name extension, then .mp4 fallback', () {
      expect(
        targetExtension(format: ExportFormat.jpg, realFormatHint: 'MOV', originalName: 'a.mp4', isVideo: true),
        '.mov',
      );
      expect(
        targetExtension(format: ExportFormat.png, originalName: 'a.webm', isVideo: true),
        '.webm',
      );
      expect(
        targetExtension(format: ExportFormat.keepOriginal, originalName: 'noext', isVideo: true),
        '.mp4',
      );
    });

    test('images unchanged when isVideo is false/missing', () {
      expect(targetExtension(format: ExportFormat.jpg, originalName: 'a.mp4'), '.jpg');
      expect(targetExtension(format: ExportFormat.png, originalName: 'a.jpg'), '.png');
    });
  });

  group('TimelineCalculator video propagation', () {
    test('isVideo reaches DryRunItem and copyWith preserves it', () {
      final plan = TimelineCalculator.calculate([videoClue(0, 'a.mp4', hint: 'MP4')]);
      expect(plan.single.isVideo, isTrue);
      expect(plan.single.copyWith(targetName: 'b.mp4').isVideo, isTrue);
      const img = MediaItemInput(incomingOrder: 0, uriString: 'u', originalName: 'a.jpg', dateModifiedSec: 1);
      expect(TimelineCalculator.calculate([img]).single.isVideo, isFalse);
    });

    test('videos get no WEBP/animated image badges', () {
      final plan = TimelineCalculator.calculate(
        [videoClue(0, 'a.webm', hint: 'WEBP', animated: true)],
        exportFormat: ExportFormat.jpg,
      );
      expect(plan.single.warningBadges, isNot(contains(WarningBadge.webpToJpg)));
      expect(plan.single.warningBadges, isNot(contains(WarningBadge.animatedFirstFrame)));
    });
  });

  group('CollisionResolver videos', () {
    test('video keeps its own extension even under JPG/PNG choice', () {
      final item = DryRunItem(
        incomingOrder: 0, uriString: 'u', originalName: 'clip.mp4',
        targetName: 'clip.mp4', originalTimeSec: 1700000000,
        assignedTimeSec: 1700000000, realFormatHint: 'MP4', isVideo: true,
      );
      expect(CollisionResolver.toBaseName(item, ExportFormat.jpg), 'clip.mp4');
      expect(CollisionResolver.toBaseName(item, ExportFormat.png), 'clip.mp4');
    });

    test('empty video name falls back to video stem, images to image stem', () {
      final v = DryRunItem(
        incomingOrder: 0, uriString: 'u', originalName: '',
        targetName: '', originalTimeSec: 1, assignedTimeSec: 1, isVideo: true,
      );
      expect(CollisionResolver.toBaseName(v, ExportFormat.jpg), 'video.mp4');
      final resolved = CollisionResolver.resolve([v, v], exportFormat: ExportFormat.jpg);
      expect(resolved.map((e) => e.targetName), ['video.mp4', 'video_1.mp4']);
    });
  });
}
