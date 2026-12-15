// V2.5 Part 2 Zone 3: bridge contract, plan pill, recovery round-trip.
import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone3/audit_video_pill.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/plan_builder.dart';
import 'package:date_resolver/zone3/plan_display_format.dart';
import 'package:date_resolver/zone3/recovery_models.dart';

ResolvedMediaItem resolved(int order, {bool video = false, String? hint}) =>
    ResolvedMediaItem(
      incomingOrder: order,
      uriString: 'content://media/$order',
      originalName: video ? 'clip$order.mp4' : 'img$order.jpg',
      dateModifiedSec: 1700000000 + order * 100,
      realFormatHint: hint,
      isVideo: video,
    );

void main() {
  group('ResolvedMediaItem.fromMap isVideo (tolerant)', () {
    test('true from bridge, missing key means image (old payloads)', () {
      final base = <String, dynamic>{
        'incomingOrder': 0, 'uriString': 'u', 'originalName': 'a.mp4',
        'dateModifiedSec': 1700000000, 'mediaStoreId': null,
        'realFormatHint': 'MP4',
      };
      expect(ResolvedMediaItem.fromMap({...base, 'isVideo': true}).isVideo, isTrue);
      expect(ResolvedMediaItem.fromMap(base).isVideo, isFalse);
    });
  });

  group('buildPlan + exportRequestsFor propagate isVideo', () {
    test('video keeps .mp4 under PNG choice and is flagged for Zone 2', () {
      final plan = buildPlan(
        [resolved(0, video: true, hint: 'MP4'), resolved(1, hint: 'JPG')],
        const TimelineSettings(),
        exportFormat: ExportFormat.png,
      );
      expect(plan[0].isVideo, isTrue);
      expect(plan[0].targetName, endsWith('.mp4'));
      expect(plan[1].isVideo, isFalse);
      expect(plan[1].targetName, endsWith('.png'));

      final reqs = exportRequestsFor(plan, exportFormat: ExportFormat.png);
      expect(reqs[0].isVideo, isTrue);
      expect(reqs[0].toMap()['isVideo'], isTrue);
      expect(reqs[1].isVideo, isFalse);
      expect(reqs[1].toMap()['isVideo'], isFalse);
    });
  });

  group('video format pill label', () {
    test('Dry Run / Audit wording: Video: X -> Output: Y', () {
      expect(
        detectedOutputLabel(realFormatHint: 'MP4', targetName: 'a.mp4', isVideo: true),
        'Video: MP4 → Output: MP4',
      );
      expect(
        detectedOutputLabel(realFormatHint: 'WEBM', targetName: 'a.webm', isVideo: true),
        'Video: WEBM → Output: WEBM',
      );
      expect(
        detectedOutputLabel(realFormatHint: null, targetName: 'a.mov', isVideo: true),
        'Video: MOV → Output: MOV',
      );
      // Images keep the V2.3 wording.
      expect(
        detectedOutputLabel(realFormatHint: 'WEBP', targetName: 'a.jpg'),
        'Detected: WEBP → Output: JPG',
      );
    });

    testWidgets('AuditVideoPill renders the video pill', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: AuditVideoPill(realFormatHint: 'MP4', targetName: 'a.mp4')),
      ));
      expect(find.text('Video: MP4 → Output: MP4'), findsOneWidget);
    });
  });

  group('recovery snapshot isVideo round-trip', () {
    test('video survives; pre-V2.5 snapshots default to image', () {
      final v = resolved(0, video: true, hint: 'MP4');
      final restored = resolvedFromOrNull(resolvedToMap(v), 0);
      expect(restored?.isVideo, isTrue);
      expect(restored?.realFormatHint, 'MP4');

      final legacy = resolvedToMap(resolved(1))..remove('isVideo');
      expect(resolvedFromOrNull(legacy, 1)?.isVideo, isFalse);
    });
  });
}
