import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/display_limits.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';
import 'package:date_resolver/zone3/home_recovery.dart';
import 'package:date_resolver/zone3/plan_builder.dart';
import 'package:date_resolver/zone3/recovery_models.dart';
import 'package:date_resolver/zone3/recovery_store.dart';

/// Records exported requests; emits per-item progress like Zone 2.
class FakeBridge extends BridgeClient {
  final StreamController<ExportProgress> _progress =
      StreamController<ExportProgress>.broadcast();
  List<ExportItemRequest> exported = const [];

  @override
  Stream<ExportProgress> get onExportProgress => _progress.stream;

  @override
  Future<ExportResult> exportItems({
    required String targetFolderName,
    required List<ExportItemRequest> items,
  }) async {
    exported = items;
    for (var i = 1; i <= items.length; i++) {
      _progress.add(ExportProgress(current: i, total: items.length));
    }
    return ExportResult(
      succeededCount: items.length,
      warningCount: 0,
      failedCount: 0,
      fileLogs: items
          .map((i) => ExportFileLog(
              originalName: i.originalName, targetName: i.targetName, status: 'success'))
          .toList(),
    );
  }
}

const _t0 = 1767225600; // fixed increasing timestamps (plan-sorted)
ResolvedMediaItem _item(int order, String name) => ResolvedMediaItem(
      incomingOrder: order, uriString: 'content://media/$name',
      originalName: name, dateModifiedSec: _t0 + order * 10,
      mediaStoreId: 1000 + order, realFormatHint: 'jpeg');

InterruptedBatch _batch(int done) => InterruptedBatch(
      resolvedItems: [_item(0, 'a.jpg'), _item(1, 'b.jpg'), _item(2, 'c.jpg')],
      settings: const AppSettings(folderName: 'Trips'), completedCount: done);

Future<void> _pumpButton(WidgetTester tester, void Function(BuildContext) onTap) =>
    tester.pumpWidget(MaterialApp(home: Builder(builder: (ctx) => ElevatedButton(
          onPressed: () => onTap(ctx), child: const Text('Open')))));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('interrupted notice: honest text, no Resume, clears batch',
      (tester) async {
    final store = RecoveryStore();
    await tester.runAsync(() => store.saveBatch(_batch(1)));
    await _pumpButton(tester, (ctx) {
      maybeShowInterruptedNotice(ctx, store: store);
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Interrupted Batch Detected'), findsOneWidget);
    expect(find.textContaining('automatically expires temporary gallery'),
        findsOneWidget);
    expect(find.textContaining('Please re-share them from Gallery'),
        findsOneWidget);
    expect(find.text('Resume remaining'), findsNothing);
    expect(find.text('Resume interrupted batch?'), findsNothing);
    expect(find.text('Clear & Dismiss'), findsOneWidget);
    await tester.tap(find.text('Clear & Dismiss'));
    await tester.pumpAndSettle();
    InterruptedBatch? after;
    await tester.runAsync(() async => after = await store.loadBatch());
    expect(after, isNull);
  });

  testWidgets('no saved batch: no interrupted notice', (tester) async {
    final store = RecoveryStore();
    await _pumpButton(tester, (ctx) {
      maybeShowInterruptedNotice(ctx, store: store);
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('DryRun->Audit reports absolute progress (offset applied)',
      (tester) async {
    final batch = _batch(1);
    final bridge = FakeBridge();
    final progress = <int>[];
    var finished = false;
    final remaining = buildPlan(batch.resolvedItems, const TimelineSettings()).sublist(1);
    await tester.pumpWidget(MaterialApp(
      home: DryRunScreen(
        plan: remaining, settings: const TimelineSettings(),
        resolvedItems: batch.resolvedItems, targetFolderName: 'Trips',
        bridge: bridge, displayLimits: const DisplayLimits(previewLimit: 1),
        batchProgressOffset: 1, onBatchProgress: progress.add,
        onBatchFinished: () => finished = true),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Showing 1 of 2'), findsOneWidget);
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(progress, [2, 3]);
    expect(finished, isTrue);
    expect(bridge.exported.map((e) => e.originalName), ['b.jpg', 'c.jpg']);
  });
}
