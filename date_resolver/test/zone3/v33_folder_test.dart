import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone3/folder_import_button.dart';
import 'package:date_resolver/zone3/folder_picker_client.dart';

Map<String, dynamic> _item(int i) => {
  'incomingOrder': i,
  'uriString': 'content://media/$i',
  'originalName': 'p$i.jpg',
  'dateModifiedSec': 1700000000 + i,
};

Map<String, dynamic> _payload(
  List<Map<String, dynamic>> items, {
  int? total,
  bool? trunc,
}) {
  final m = <String, dynamic>{'items': items};
  if (total != null) m['totalFound'] = total;
  if (trunc != null) m['truncated'] = trunc;
  return m;
}

void _setMock(Future<Object?> Function(MethodCall)? h) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(FolderPickerClient.channelName),
          h,
        );

Widget _wrap(FolderImportButton b) => MaterialApp(home: Scaffold(body: Center(child: b)));
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => _setMock(null));

  test('client: null reply (cancel) reads as cancelled', () async {
    _setMock((call) async => null);
    final r = await FolderPickerClient().pickFolder();
    expect(r.cancelled, isTrue);
    expect(r.items, isEmpty);
    expect(r.statusMessage(), 'Folder selection cancelled.');
  });

  test('client: missing native side reads as cancelled', () async {
    _setMock(null);
    final r = await FolderPickerClient().pickFolder();
    expect(r.cancelled, isTrue);
  });

  test('client: payload parses items and truncation (Q2)', () async {
    _setMock((call) async => _payload([_item(0)], total: 305, trunc: true));
    final r = await FolderPickerClient().pickFolder();
    expect(r.cancelled, isFalse);
    expect(r.items.single.uriString, 'content://media/0');
    expect(r.items.single.originalName, 'p0.jpg');
    expect(r.totalFound, 305);
    expect(r.isTruncated, isTrue);
    expect(
      r.statusMessage(),
      'Loaded 1 of 305 photos/videos. Folder limit reached.',
    );
  });

  test('client: totalFound falls back to item count', () async {
    _setMock((call) async => _payload([_item(0), _item(1)]));
    final r = await FolderPickerClient().pickFolder();
    expect(r.totalFound, 2);
    expect(r.isTruncated, isFalse);
    expect(r.statusMessage(), '2 items ready.');
  });

  test('client: empty folder is not cancelled (Q3 notice)', () async {
    _setMock((call) async => _payload([], total: 0, trunc: false));
    final r = await FolderPickerClient().pickFolder();
    expect(r.cancelled, isFalse);
    expect(r.isEmpty, isTrue);
    expect(
      r.statusMessage(),
      'No supported photos or videos found in that folder.',
    );
  });

  test('client: PlatformException propagates (busy/scan)', () async {
    _setMock(
      (call) async => throw PlatformException(code: 'ERR_FOLDER_SCAN_FAILED'),
    );
    await expectLater(
      FolderPickerClient().pickFolder(),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code',
            'ERR_FOLDER_SCAN_FAILED'),
      ),
    );
  });

  testWidgets('widget: tap delivers result to owner callback', (tester) async {
    _setMock((call) async => _payload([_item(0)], total: 1, trunc: false));
    FolderIngestResult? got;
    String? err;
    await tester.pumpWidget(
      _wrap(
        FolderImportButton(
          onResult: (r) => got = r,
          onErrorStatus: (m) => err = m,
        ),
      ),
    );
    expect(find.text('Select Folder to Process'), findsOneWidget);
    await tester.tap(find.text('Select Folder to Process'));
    await tester.pumpAndSettle();
    expect(err, isNull);
    expect(got?.cancelled, isFalse);
    expect(got?.items.length, 1);
  });

  testWidgets('widget: busy guard blocks a second tap', (tester) async {
    final gate = Completer<Object?>();
    var calls = 0;
    _setMock((call) {
      calls++;
      return gate.future;
    });
    var results = 0;
    await tester.pumpWidget(
      _wrap(
        FolderImportButton(
          onResult: (_) => results++,
          onErrorStatus: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('Select Folder to Process'));
    await tester.pump();
    expect(find.text('Scanning folder…'), findsOneWidget);
    await tester.tap(find.text('Scanning folder…'));
    await tester.pump();
    expect(calls, 1);
    gate.complete(_payload([_item(0)], total: 1, trunc: false));
    await tester.pumpAndSettle();
    expect(results, 1);
    expect(find.text('Select Folder to Process'), findsOneWidget);
  });

  testWidgets('widget: PlatformException routes to error status', (
    tester,
  ) async {
    _setMock(
      (call) async =>
          throw PlatformException(code: 'ERR_FOLDER_PICKER_BUSY'),
    );
    FolderIngestResult? got;
    String? err;
    await tester.pumpWidget(
      _wrap(
        FolderImportButton(
          onResult: (r) => got = r,
          onErrorStatus: (m) => err = m,
        ),
      ),
    );
    await tester.tap(find.text('Select Folder to Process'));
    await tester.pumpAndSettle();
    expect(got, isNull);
    expect(err, 'Folder import failed: ERR_FOLDER_PICKER_BUSY');
  });
}
