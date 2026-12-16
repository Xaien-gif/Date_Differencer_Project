import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/export_format_selector.dart';
import 'package:date_resolver/zone3/plan_display_format.dart';

ResolvedMediaItem _resolved({required String name, String? hint}) =>
    ResolvedMediaItem(incomingOrder: 0, uriString: 'content://media/$name',
        originalName: name, dateModifiedSec: 1700000000, realFormatHint: hint);

Widget _selector(ExportFormat format, {bool hasJpg = true, int quality = 90}) =>
    MaterialApp(home: Scaffold(body: ExportFormatSelector(format: format,
        quality: quality, hasJpgOriginal: hasJpg,
        onFormatChanged: (_) {}, onQualityChanged: (_) {})));

void main() {
  group('ExportItemRequest V2.3 wire fields', () {
    test('defaults are jpg / 90 for V1 callers', () {
      const r = ExportItemRequest(uriString: 'u', originalName: 'a.jpg',
          targetName: 'a.jpg', assignedTimeSec: 1);
      expect(r.toMap()['exportFormat'], 'jpg');
      expect(r.toMap()['jpgQuality'], 90);
    });

    test('explicit format/quality round-trip and clamp', () {
      const hi = ExportItemRequest(uriString: 'u', originalName: 'a.jpg',
          targetName: 'a.png', assignedTimeSec: 1,
          exportFormat: ExportFormat.png, jpgQuality: 250);
      expect(hi.toMap()['exportFormat'], 'png');
      expect(hi.toMap()['jpgQuality'], 100);
      const lo = ExportItemRequest(uriString: 'u', originalName: 'a.jpg',
          targetName: 'a.webp', assignedTimeSec: 1,
          exportFormat: ExportFormat.keepOriginal, jpgQuality: 0);
      expect(lo.toMap()['exportFormat'], 'keepOriginal');
      expect(lo.toMap()['jpgQuality'], 1);
    });

    test('exportRequestsFor stamps every plan item', () {
      const plan = [
        DryRunItem(incomingOrder: 0, uriString: 'u1', originalName: 'a.jpg',
            targetName: 'a.png', originalTimeSec: 1700000000,
            assignedTimeSec: 1700000000, warningBadges: []),
        DryRunItem(incomingOrder: 1, uriString: 'u2', originalName: 'b.jpg',
            targetName: 'b.png', originalTimeSec: 1700000005,
            assignedTimeSec: 1700000005, warningBadges: []),
      ];
      final reqs = exportRequestsFor(plan, preserveGps: true,
          exportFormat: ExportFormat.png, jpgQuality: 42);
      expect(reqs, hasLength(2));
      expect(reqs.every((r) => r.exportFormat == ExportFormat.png), isTrue);
      expect(reqs.every((r) => r.jpgQuality == 42), isTrue);
      expect(reqs.every((r) => r.preserveGps), isTrue);
      expect(reqs.map((r) => r.targetName), ['a.png', 'b.png']);
    });
  });

  group('pure selector helpers', () {
    test('qualitySliderEnabled matrix', () {
      expect(qualitySliderEnabled(ExportFormat.jpg, hasJpgOriginal: false), isTrue);
      expect(qualitySliderEnabled(ExportFormat.png, hasJpgOriginal: true), isFalse);
      expect(qualitySliderEnabled(ExportFormat.keepOriginal, hasJpgOriginal: true), isTrue);
      expect(qualitySliderEnabled(ExportFormat.keepOriginal, hasJpgOriginal: false), isFalse);
    });

    test('qualityLabel tiers incl. <60 warning', () {
      expect(qualityLabel(95), '95 · High Quality');
      expect(qualityLabel(80), '80 · Good Quality');
      expect(qualityLabel(65), '65 · Balanced Quality');
      expect(qualityLabel(40), contains('Low Quality'));
      expect(qualityLabel(0), startsWith('1 ·'));
      expect(qualityLabel(250), startsWith('100 ·'));
    });

    test('batchHasJpgOriginal by hint, then by name', () {
      expect(batchHasJpgOriginal([_resolved(name: 'a.dat', hint: 'JPG')]), isTrue);
      expect(batchHasJpgOriginal([_resolved(name: 'a.dat', hint: 'jpeg')]), isTrue);
      expect(batchHasJpgOriginal([_resolved(name: 'photo.JPG')]), isTrue);
      expect(batchHasJpgOriginal([_resolved(name: 'a.webp', hint: 'WEBP')]), isFalse);
      expect(batchHasJpgOriginal(const []), isFalse);
    });

    test('exportSummaryText for all three formats', () {
      expect(exportSummaryText(ExportFormat.jpg, 90), 'Export: JPG · Quality 90');
      expect(exportSummaryText(ExportFormat.png, 30), 'Export: PNG · Lossless (100%)');
      expect(exportSummaryText(ExportFormat.keepOriginal, 75, hasJpgOriginal: true),
          'Export: Keep Original Format · JPG quality 75');
      expect(exportSummaryText(ExportFormat.keepOriginal, 75),
          'Export: Keep Original Format · Lossless');
    });
  });

  group('detectedOutputLabel', () {
    test('no hint, same format, converted, jpeg ext', () {
      expect(detectedOutputLabel(realFormatHint: null, targetName: 'a.png'), 'Output: PNG');
      expect(detectedOutputLabel(realFormatHint: null, targetName: 'a.jpeg'), 'Output: JPG');
      expect(detectedOutputLabel(realFormatHint: 'JPG', targetName: 'a.jpg'), 'Format: JPG');
      expect(detectedOutputLabel(realFormatHint: 'WEBP', targetName: 'a.png'),
          'Detected: WEBP → Output: PNG');
      expect(detectedOutputLabel(realFormatHint: 'webp', targetName: 'a.webp'), 'Format: WEBP');
    });
  });

  testWidgets('PNG hides slider and shows lossless note', (tester) async {
    await tester.pumpWidget(_selector(ExportFormat.png));
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Lossless (100%)'), findsOneWidget); // purple badge (V4.1 Q4)
  });

  testWidgets('JPG shows slider with quality label', (tester) async {
    await tester.pumpWidget(_selector(ExportFormat.jpg));
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('90 · High Quality'), findsOneWidget);
  });

  testWidgets('Keep Original with JPG original scopes slider note', (tester) async {
    await tester.pumpWidget(_selector(ExportFormat.keepOriginal, hasJpg: true, quality: 55));
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('55 · Low Quality — photos may look soft'), findsOneWidget);
    expect(find.text('Applies only to JPG originals in this batch.'), findsOneWidget);
  });

  testWidgets('Keep Original without JPG original is lossless, no slider', (tester) async {
    await tester.pumpWidget(_selector(ExportFormat.keepOriginal, hasJpg: false));
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Lossless (100%)'), findsOneWidget);
    expect(find.text('Quality applies only to JPG originals.'), findsOneWidget);
  });

  testWidgets('slider drag updates locally, parent callback silent', (tester) async {
    int? reported;
    Widget app(int q) => MaterialApp(home: Scaffold(body: ExportFormatSelector(
        format: ExportFormat.jpg, quality: q, hasJpgOriginal: true,
        onFormatChanged: (_) {}, onQualityChanged: (v) => reported = v)));
    await tester.pumpWidget(app(90));
    // Simulate one drag frame: parent does NOT rebuild (quality prop stays
    // 90), yet thumb + label must already follow locally.
    tester.widget<Slider>(find.byType(Slider)).onChanged!(55.0);
    await tester.pump();
    expect(reported, 55);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 55.0);
    expect(find.text('55 · Low Quality — photos may look soft'), findsOneWidget);
    // A genuine external quality change is still adopted on rebuild.
    await tester.pumpWidget(app(70));
    expect(find.text('70 · Good Quality'), findsOneWidget);
  });
}
