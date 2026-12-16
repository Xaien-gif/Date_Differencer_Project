// test/zone3/v23_dryrun_test.dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';

/// Captures the items Zone 3 sends to Zone 2; every item succeeds.
class _CapturingBridge extends BridgeClient {
  final StreamController<ExportProgress> _progress =
      StreamController<ExportProgress>.broadcast();
  List<ExportItemRequest> captured = const [];

  @override
  Stream<ExportProgress> get onExportProgress => _progress.stream;

  @override
  Future<ExportResult> exportItems({
    required String targetFolderName,
    required List<ExportItemRequest> items,
  }) async {
    captured = items;
    return ExportResult(
      succeededCount: items.length,
      warningCount: 0,
      failedCount: 0,
      fileLogs: [
        for (final i in items)
          ExportFileLog(
            originalName: i.originalName,
            targetName: i.targetName,
            status: 'success',
            errorCode: null,
            reason: null,
          ),
      ],
    );
  }
}

void main() {
  testWidgets('Dry Run stamps format/quality on Approve', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _CapturingBridge();
    await tester.pumpWidget(MaterialApp(
      home: DryRunScreen(
        plan: const [
          DryRunItem(
            incomingOrder: 0,
            uriString: 'content://secret/1',
            originalName: 'a.webp',
            targetName: 'a.webp',
            originalTimeSec: 1700000000,
            assignedTimeSec: 1700000000,
            warningBadges: [],
            realFormatHint: 'WEBP',
          ),
        ],
        settings: const TimelineSettings(),
        resolvedItems: const [
          ResolvedMediaItem(
            incomingOrder: 0,
            uriString: 'content://secret/1',
            originalName: 'a.webp',
            dateModifiedSec: 1700000000,
            realFormatHint: 'WEBP',
          ),
        ],
        targetFolderName: 'DateResolver',
        bridge: bridge,
        preserveGps: true,
        exportFormat: ExportFormat.keepOriginal,
        jpgQuality: 75,
      ),
    ));
    expect(find.text('Export: Keep Original Format · Lossless'), findsOneWidget);
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(bridge.captured, hasLength(1));
    final map = bridge.captured.single.toMap();
    expect(map['exportFormat'], 'keepOriginal');
    expect(map['jpgQuality'], 75);
    expect(map['preserveGps'], isTrue);
  });

  testWidgets('Dry Run PNG summary is lossless', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: DryRunScreen(
        plan: const [
          DryRunItem(
            incomingOrder: 0,
            uriString: 'u',
            originalName: 'a.jpg',
            targetName: 'a.png',
            originalTimeSec: 1700000000,
            assignedTimeSec: 1700000000,
            warningBadges: [],
          ),
        ],
        settings: const TimelineSettings(),
        targetFolderName: 'DateResolver',
        bridge: _CapturingBridge(),
        exportFormat: ExportFormat.png,
        jpgQuality: 30,
      ),
    ));
    expect(find.text('Export: PNG · Lossless (100%)'), findsOneWidget);
  });

  testWidgets('360dp Dry Run: centered pill AppBar & header scrolls with list',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final plan = [
      for (var i = 0; i < 14; i++)
        DryRunItem(
          incomingOrder: i,
          uriString: 'content://secret/$i',
          originalName: 'img_$i.png',
          targetName: 'img_$i.jpg',
          originalTimeSec: 1700000000 + i,
          assignedTimeSec: 1700000000 + i,
        ),
    ];
    await tester.pumpWidget(MaterialApp(
      home: DryRunScreen(
        plan: plan,
        settings: const TimelineSettings(),
        targetFolderName: 'MyFolder',
        bridge: _CapturingBridge(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.centerTitle, isTrue);
    final headerText = find.text('14 items → Pictures/MyFolder/');
    expect(headerText, findsOneWidget);
    final startTop = tester.getTopLeft(headerText).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    if (headerText.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(headerText).dy, lessThan(startTop));
    }
  });
}