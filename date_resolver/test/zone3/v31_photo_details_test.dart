import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/plan_card_sheet.dart';
import 'package:date_resolver/zone3/recovery_models.dart';

ResolvedMediaItem _resolved({bool withDates = true}) => ResolvedMediaItem(
      incomingOrder: 0,
      uriString: 'content://media/1',
      originalName: 'IMG_1.jpg',
      dateModifiedSec: 1700000000,
      mediaStoreId: 42,
      embeddedDateTimeOriginalSec: withDates ? 1600000000 : null,
      embeddedDateTimeDigitizedSec: withDates ? 1600000001 : null,
      embeddedGpsDateStamp: withDates ? '2020:09:13' : null,
      embeddedMediaCreatedSec: withDates ? 1500000000 : null,
      dateAddedSec: withDates ? 1650000000 : null,
    );

void main() {
  group('V3.1 preserve photo details settings', () {
    test('defaults ON everywhere, GPS stays independent OFF', () {
      expect(const AppSettings().preservePhotoDetails, isTrue);
      expect(const AppSettings().preserveGps, isFalse);
      expect(const ExportItemRequest(
        uriString: 'u', originalName: 'a.jpg', targetName: 'b.jpg', assignedTimeSec: 1,
      ).preservePhotoDetails, isTrue);
    });

    test('legacy settings missing the key parse as ON', () {
      expect(AppSettings.fromMap({}).preservePhotoDetails, isTrue);
      expect(AppSettings.fromMap({'preserveGps': true}).preservePhotoDetails, isTrue);
      expect(AppSettings.fromMap({'preservePhotoDetails': false}).preservePhotoDetails, isFalse);
    });

    test('explicit OFF round-trips through persistence', () {
      const off = AppSettings(preservePhotoDetails: false);
      expect(off.toMap()['preservePhotoDetails'], isFalse);
      expect(AppSettings.fromMap(off.toMap()).preservePhotoDetails, isFalse);
    });

    test('exportRequestsFor stamps both flags independently', () {
      const plan = [DryRunItem(
        incomingOrder: 0, uriString: 'u', originalName: 'a.jpg',
        targetName: 'b.jpg', originalTimeSec: 1, assignedTimeSec: 2,
      )];
      final requests = exportRequestsFor(plan, preserveGps: true, preservePhotoDetails: false);
      expect(requests.single.preserveGps, isTrue);
      expect(requests.single.preservePhotoDetails, isFalse);
      expect(requests.single.toMap()['preservePhotoDetails'], isFalse);
      expect(requests.single.toMap()['preserveGps'], isTrue);
    });
  });

  group('V3.1 sniffed date fields', () {
    test('fromMap parses new fields and tolerates missing keys', () {
      final full = ResolvedMediaItem.fromMap({
        'incomingOrder': 0, 'uriString': 'u', 'originalName': 'a.jpg',
        'dateModifiedSec': 1700000000, 'mediaStoreId': 42,
        'embeddedDateTimeOriginalSec': 1600000000,
        'embeddedDateTimeDigitizedSec': 1600000001,
        'embeddedGpsDateStamp': '2020:09:13',
        'embeddedMediaCreatedSec': 1500000000,
        'dateAddedSec': 1650000000,
      });
      expect(full.embeddedDateTimeOriginalSec, 1600000000);
      expect(full.embeddedGpsDateStamp, '2020:09:13');
      expect(full.dateAddedSec, 1650000000);

      final bare = ResolvedMediaItem.fromMap({
        'incomingOrder': 0, 'uriString': 'u', 'originalName': 'a.jpg', 'dateModifiedSec': 5,
      });
      expect(bare.embeddedDateTimeOriginalSec, isNull);
      expect(bare.embeddedGpsDateStamp, isNull);
      expect(bare.dateAddedSec, isNull);
    });

    test('interrupted-batch serialization round-trips new fields', () {
      final restored = resolvedFromOrNull(resolvedToMap(_resolved()), 0);
      expect(restored, isNotNull);
      expect(restored!.embeddedDateTimeOriginalSec, 1600000000);
      expect(restored.embeddedDateTimeDigitizedSec, 1600000001);
      expect(restored.embeddedGpsDateStamp, '2020:09:13');
      expect(restored.embeddedMediaCreatedSec, 1500000000);
      expect(restored.dateAddedSec, 1650000000);
      expect(restored.dateModifiedSec, 1700000000);
    });
  });

  testWidgets('Raw Fields sheet splits Embedded vs Filesystem dates', (tester) async {
    const item = DryRunItem(
      incomingOrder: 0, uriString: 'content://media/1', originalName: 'IMG_1.jpg',
      targetName: 'IMG_1.jpg', originalTimeSec: 1600000000, assignedTimeSec: 1600000000,
    );
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showPlanCardSheet(
            context,
            index: 0,
            item: item,
            resolved: _resolved(),
            settings: const TimelineSettings(),
          ),
          child: const Text('open'),
        ),
      )),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Embedded Media Dates (Inside File)'), findsOneWidget);
    expect(find.text('Filesystem Dates (Android)'), findsOneWidget);
    expect(find.text('File & Pipeline Details'), findsOneWidget);
    expect(find.text('DateTimeOriginal'), findsOneWidget);
    expect(find.text('GPS Date Stamp'), findsOneWidget);
    expect(find.text('2020:09:13'), findsOneWidget);
    expect(find.text('Media Created'), findsOneWidget);
    expect(find.text('Date Modified'), findsOneWidget);
    expect(find.text('Date Added'), findsOneWidget);
    expect(find.text('Timeline anchor'), findsOneWidget);
  });

  testWidgets('Raw Fields sheet shows Unknown for empty embedded dates', (tester) async {
    const item = DryRunItem(
      incomingOrder: 0, uriString: 'content://media/1', originalName: 'IMG_1.jpg',
      targetName: 'IMG_1.jpg', originalTimeSec: 1700000000, assignedTimeSec: 1700000000,
    );
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showPlanCardSheet(
            context,
            index: 0,
            item: item,
            resolved: _resolved(withDates: false),
            settings: const TimelineSettings(),
          ),
          child: const Text('open'),
        ),
      )),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Unknown'), findsWidgets);
  });
}
