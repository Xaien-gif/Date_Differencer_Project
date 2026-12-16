// test/zone3/v24_models_store_test.dart
import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/plan_builder.dart';
import 'package:date_resolver/zone3/recovery_models.dart';
import 'package:date_resolver/zone3/recovery_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ResolvedMediaItem item(int order, int dateSec) => ResolvedMediaItem(
  incomingOrder: order,
  uriString: 'content://media/$order',
  originalName: 'img$order.jpg',
  dateModifiedSec: dateSec,
  mediaStoreId: order,
);

void main() {
  group('AppSettings defaults match locked first-run behaviour', () {
    test('V1 defaults', () {
      const s = AppSettings();
      expect(s.stepSec, 1);
      expect(s.pauseSec, 30);
      expect(s.gapSec, 180);
      expect(s.customStepSec, isNull);
      expect(s.folderName, 'DateResolver');
      expect(s.recentFolders, ['DateResolver']);
      expect(s.preserveGps, isFalse);
      expect(s.exportFormat, ExportFormat.jpg);
      expect(s.jpgQuality, 90);
      expect(s.filenameLimit, isNull);
      expect(s.previewLimit, isNull);
    });

    test('round-trip keeps customs, GPS, format, quality, limiters', () {
      const s = AppSettings(
        stepSec: 45,
        pauseSec: 90,
        gapSec: 240,
        customStepSec: 45,
        customPauseSec: 90,
        customGapSec: 240,
        folderName: 'Trips',
        recentFolders: ['Trips', 'DateResolver'],
        preserveGps: true,
        exportFormat: ExportFormat.png,
        jpgQuality: 55,
        filenameLimit: 9,
        previewLimit: 12,
        customFilenameLimit: 9,
        customPreviewLimit: 12,
      );
      final r = AppSettings.fromMap(s.toMap().cast<String, dynamic>());
      expect(r.stepSec, 45);
      expect(r.customGapSec, 240);
      expect(r.folderName, 'Trips');
      expect(r.recentFolders, ['Trips', 'DateResolver']);
      expect(r.preserveGps, isTrue);
      expect(r.exportFormat, ExportFormat.png);
      expect(r.jpgQuality, 55);
      expect(r.filenameLimit, 9);
      expect(r.customPreviewLimit, 12);
      expect(r.timeline.stepOffsetSec, 45);
      expect(r.displayLimits.previewLimit, 12);
    });

    test('fromMap clamps junk and falls back safely', () {
      final r = AppSettings.fromMap({
        'stepSec': 99999,
        'pauseSec': -5,
        'jpgQuality': 0,
        'folderName': '  ',
        'recentFolders': ['A', 'A', '', 'B', 'C', 'D', 'E', 'F'],
        'exportFormat': 'nonsense',
        'preserveGps': 'yes',
      });
      expect(r.stepSec, 3600);
      expect(r.pauseSec, 0);
      expect(r.jpgQuality, 1);
      expect(r.folderName, 'DateResolver');
      expect(
        r.recentFolders,
        ['A', 'B', 'C', 'D', 'E', 'F'],
      ); // V4.1: max-6 presets
      expect(r.exportFormat, ExportFormat.jpg);
      expect(r.preserveGps, isFalse);
    });

    test('wrong-typed values become defaults, never throw', () {
      final r = AppSettings.fromMap({'stepSec': 'fast', 'gapSec': null});
      expect(r.stepSec, 1);
      expect(r.gapSec, 180);
    });
  });

  group('InterruptedBatch map tolerance', () {
    test('tryFromMap skips unreadable items and clamps progress', () {
      final b = InterruptedBatch.tryFromMap({
        'completedCount': 99,
        'items': [
          resolvedToMap(item(0, 1000)),
          {'uriString': ''},
          'garbage',
          resolvedToMap(item(2, 3000)),
        ],
      });
      expect(b, isNotNull);
      expect(b!.total, 2);
      expect(b.completedCount, 2);
      expect(b.remaining, 0);
      expect(b.settings.stepSec, 1);
    });

    test('null when items missing or empty', () {
      expect(InterruptedBatch.tryFromMap({}), isNull);
      expect(InterruptedBatch.tryFromMap({'items': []}), isNull);
      expect(InterruptedBatch.tryFromMap({'items': 'nope'}), isNull);
    });

    test('rebuilt Zone 1 plan is deterministic (suffix identical)', () {
      final items = [item(0, 1000), item(1, 1005), item(2, 5000)];
      const s = TimelineSettings(stepOffsetSec: 7, batchGapSec: 60);
      final full = buildPlan(items, s);
      final again = buildPlan(items, s).sublist(1);
      expect(again.length, 2);
      expect(
        again.map((e) => e.targetName),
        full.sublist(1).map((e) => e.targetName),
      );
      expect(
        again.map((e) => e.assignedTimeSec),
        full.sublist(1).map((e) => e.assignedTimeSec),
      );
    });
  });

  group('RecoveryStore over mocked preferences', () {
    final store = RecoveryStore();

    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('settings save/load round-trip; empty store -> null', () async {
      expect(await store.loadSettings(), isNull);
      const s = AppSettings(stepSec: 45, customStepSec: 45, jpgQuality: 70);
      await store.saveSettings(s);
      final r = await store.loadSettings();
      expect(r!.stepSec, 45);
      expect(r.customStepSec, 45);
      expect(r.jpgQuality, 70);
    });

    test('batch round-trip; progress key wins; clear removes', () async {
      final batch = InterruptedBatch(
        resolvedItems: [item(0, 1000), item(1, 2000)],
        settings: const AppSettings(folderName: 'Trips'),
        completedCount: 1,
      );
      await store.saveBatch(batch);
      await store.updateBatchProgress(2);
      final r = await store.loadBatch();
      expect(r!.total, 2);
      expect(r.completedCount, 2);
      expect(r.remaining, 0);
      expect(r.settings.folderName, 'Trips');
      expect(r.resolvedItems[1].originalName, 'img1.jpg');
      await store.clearBatch();
      expect(await store.loadBatch(), isNull);
    });

    test('corrupt stored JSON loads as null, never throws', () async {
      SharedPreferences.setMockInitialValues({
        RecoveryStore.settingsKey: 'not json',
        RecoveryStore.batchKey: '{broken',
      });
      expect(await store.loadSettings(), isNull);
      expect(await store.loadBatch(), isNull);
    });
  });
}