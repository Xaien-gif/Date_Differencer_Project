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
Map<String, dynamic> _payload(List<Map<String, dynamic>> items,
    {int? total, bool? trunc}) {
  final m = <String, dynamic>{'items': items};
  if (total != null) m['totalFound'] = total;
  if (trunc != null) m['truncated'] = trunc;
  return m;
}
void _setMock(Future<Object?> Function(MethodCall)? h) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(FolderPickerClient.channelName), h);
Widget _wrap(FolderImportButton b) => MaterialApp(home: Scaffold(body: Center(child: b)));
FolderImportButton _button(void Function(FolderIngestResult) onR) =>
    FolderImportButton(onResult: onR, onErrorStatus: (_) {});
/// Infinix Smart 8 narrow-screen guard (360dp wide, 1.0 dpr).
void _setNarrow(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => _setMock(null));
  test('client: pickFiles parses payload, fromFolder false', () async {
    String? method;
    _setMock((call) async {
      method = call.method;
      return _payload([_item(0)], total: 305, trunc: true);
    });
    final r = await FolderPickerClient().pickFiles();
    expect(method, 'pickFiles');
    expect(r.fromFolder, isFalse);
    expect(r.cancelled, isFalse);
    expect(r.items.single.uriString, 'content://media/0');
    expect(r.totalFound, 305);
    expect(r.isTruncated, isTrue);
    expect(r.statusMessage(), 'Loaded 1 of 305 photos/videos. File limit reached.');
  });
  test('client: null reply (cancel) reads as files-cancelled', () async {
    _setMock((call) async => null);
    final r = await FolderPickerClient().pickFiles();
    expect(r.cancelled, isTrue);
    expect(r.fromFolder, isFalse);
    expect(r.statusMessage(), 'File selection cancelled.');
  });
  test('client: missing native side reads as files-cancelled', () async {
    _setMock(null);
    final r = await FolderPickerClient().pickFiles();
    expect(r.cancelled, isTrue);
    expect(r.statusMessage(), 'File selection cancelled.');
  });
  test('client: empty selection notice, not cancelled (Q3)', () async {
    _setMock((call) async => _payload([], total: 0, trunc: false));
    final r = await FolderPickerClient().pickFiles();
    expect(r.cancelled, isFalse);
    expect(r.isEmpty, isTrue);
    expect(r.statusMessage(), 'No supported photos or videos in that selection.');
  });
  test('client: PlatformException propagates (busy/scan)', () async {
    _setMock((call) async => throw PlatformException(code: 'ERR_FOLDER_SCAN_FAILED'));
    await expectLater(FolderPickerClient().pickFiles(), throwsA(isA<PlatformException>()
        .having((e) => e.code, 'code', 'ERR_FOLDER_SCAN_FAILED')));
  });
  testWidgets('widget: both short idle labels, files tap delivers', (tester) async {
    _setMock((call) async => _payload([_item(0)], total: 1, trunc: false));
    FolderIngestResult? got;
    String? err;
    await tester.pumpWidget(_wrap(FolderImportButton(
        onResult: (r) => got = r, onErrorStatus: (m) => err = m)));
    expect(find.text('Select Folder'), findsOneWidget);
    expect(find.text('Select Files'), findsOneWidget);
    await tester.tap(find.text('Select Files'));
    await tester.pumpAndSettle();
    expect(err, isNull);
    expect(got?.fromFolder, isFalse);
    expect(got?.items.length, 1);
  });
  testWidgets('widget: busy files blocks folder tap (shared guard)', (tester) async {
    final gate = Completer<Object?>();
    var calls = 0;
    _setMock((call) {
      calls++;
      return gate.future;
    });
    FolderIngestResult? got;
    await tester.pumpWidget(_wrap(_button((r) => got = r)));
    await tester.tap(find.text('Select Files'));
    await tester.pump();
    expect(find.text('Scanning files…'), findsOneWidget);
    await tester.tap(find.text('Select Folder'));
    await tester.pump();
    expect(calls, 1);
    gate.complete(_payload([_item(0)], total: 1, trunc: false));
    await tester.pumpAndSettle();
    expect(got?.items.length, 1);
    expect(find.text('Select Files'), findsOneWidget);
  });
  testWidgets('widget: PlatformException routes to error status', (tester) async {
    _setMock((call) async => throw PlatformException(code: 'ERR_FOLDER_PICKER_BUSY'));
    FolderIngestResult? got;
    String? err;
    await tester.pumpWidget(_wrap(FolderImportButton(
        onResult: (r) => got = r, onErrorStatus: (m) => err = m)));
    await tester.tap(find.text('Select Files'));
    await tester.pumpAndSettle();
    expect(got, isNull);
    expect(err, 'Folder import failed: ERR_FOLDER_PICKER_BUSY');
  });
  testWidgets('widget 360dp: idle labels fit without overflow', (tester) async {
    _setNarrow(tester);
    _setMock((call) async => _payload([], total: 0, trunc: false));
    await tester.pumpWidget(_wrap(_button((_) {})));
    await tester.pump();
    expect(find.text('Select Folder'), findsOneWidget);
    expect(find.text('Select Files'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('widget 360dp: busy folder/files labels fit', (tester) async {
    _setNarrow(tester);
    final gate = Completer<Object?>();
    _setMock((call) => gate.future);
    await tester.pumpWidget(_wrap(_button((_) {})));
    await tester.tap(find.text('Select Folder'));
    await tester.pump();
    expect(find.text('Scanning folder…'), findsOneWidget);
    expect(tester.takeException(), isNull);
    gate.complete(_payload([_item(0)], total: 1, trunc: false));
    await tester.pumpAndSettle();
    final gate2 = Completer<Object?>();
    _setMock((call) => gate2.future);
    await tester.tap(find.text('Select Files'));
    await tester.pump();
    expect(find.text('Scanning files…'), findsOneWidget);
    expect(tester.takeException(), isNull);
    gate2.complete(_payload([_item(0)], total: 1, trunc: false));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
