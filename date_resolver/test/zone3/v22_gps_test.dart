import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';
import 'package:date_resolver/zone3/preserve_gps_toggle.dart';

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
  testWidgets('GPS toggle renders OFF by default and reports taps', (
    tester,
  ) async {
    bool? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PreserveGpsToggle(
            value: false,
            onChanged: (v) => changed = v,
          ),
        ),
      ),
    );
    expect(find.text('Preserve GPS location'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.tap(find.byType(Switch));
    expect(changed, isTrue);
  });

  test('ExportItemRequest defaults preserveGps=false, true round-trips', () {
    const off = ExportItemRequest(
      uriString: 'u',
      originalName: 'a.jpg',
      targetName: 'a.jpg',
      assignedTimeSec: 1,
    );
    expect(off.toMap()['preserveGps'], isFalse);
    const on = ExportItemRequest(
      uriString: 'u',
      originalName: 'a.jpg',
      targetName: 'a.jpg',
      assignedTimeSec: 1,
      preserveGps: true,
    );
    expect(on.toMap()['preserveGps'], isTrue);
  });

  testWidgets('Dry Run stamps preserveGps=true on every export item', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _CapturingBridge();
    const plan = [
      DryRunItem(
        incomingOrder: 0,
        uriString: 'content://secret/1',
        originalName: 'a.jpg',
        targetName: 'a.jpg',
        originalTimeSec: 1700000000,
        assignedTimeSec: 1700000000,
        warningBadges: [],
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: DryRunScreen(
          plan: plan,
          settings: const TimelineSettings(),
          targetFolderName: 'DateResolver',
          bridge: bridge,
          preserveGps: true,
        ),
      ),
    );
    await tester.tap(find.text('Approve Export'));
    await tester.pumpAndSettle();
    expect(bridge.captured, hasLength(1));
    expect(bridge.captured.single.toMap()['preserveGps'], isTrue);
  });
}
