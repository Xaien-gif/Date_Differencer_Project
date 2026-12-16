import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/plan_card.dart';
import 'package:date_resolver/zone3/plan_card_thumbnail.dart';
import 'package:date_resolver/zone3/thumbnail_client.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=',
);
const _orig = 'f48f0793abc1234567890def12345671aa2af.png';
Future<Uint8List?> _null(String u, {required bool isVideo}) async => null;
Future<Uint8List?> _boom(String u, {required bool isVideo}) async =>
    throw Exception('bad');
Widget _wrap(Widget c) => MaterialApp(
  home: Scaffold(body: Center(child: c)),
);
PlanCardThumbnail _thumb(String uri, bool video, ThumbnailLoadFn? loader) =>
    PlanCardThumbnail(uriString: uri, isVideo: video, loader: loader);
void _setMock(Future<Object?> Function(MethodCall)? h) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(ThumbnailClient.channelName),
          h,
        );

Widget _card360() {
  final base = DateTime(2026, 12, 15, 2, 35, 52).millisecondsSinceEpoch ~/ 1000;
  return PlanCard(
    index: 0,
    item: DryRunItem(
      incomingOrder: 0,
      uriString: 'u360',
      originalName: _orig,
      targetName: _orig.replaceAll('.png', '.jpg'),
      originalTimeSec: base,
      assignedTimeSec: base + 1,
      warningBadges: const [WarningBadge.stepOffset],
      realFormatHint: 'WEBP',
    ),
    resolved: null,
    settings: const TimelineSettings(stepOffsetSec: 1),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => ThumbnailClient.instance.clearCache());
  tearDown(() => _setMock(null));
  test('client: bytes over channel, then served from cache', () async {
    var calls = 0;
    _setMock((call) async {
      calls++;
      return _png;
    });
    final c = ThumbnailClient();
    expect(await c.load('u1', isVideo: false), _png);
    expect(await c.load('u1', isVideo: false), _png);
    expect(calls, 1);
  });
  test('client: concurrent loads for one URI are deduped', () async {
    var calls = 0;
    final gate = Completer<Object?>();
    _setMock((call) async {
      calls++;
      return gate.future;
    });
    final c = ThumbnailClient();
    final f1 = c.load('u2', isVideo: true);
    final f2 = c.load('u2', isVideo: true);
    expect(identical(f1, f2), isTrue);
    gate.complete(_png);
    expect(await f1, _png);
    expect(calls, 1);
  });
  test('client: failures not cached; retry can succeed', () async {
    var fail = true;
    _setMock((call) async {
      if (fail) throw PlatformException(code: 'ERR_THUMBNAIL_FAILED');
      return _png;
    });
    final c = ThumbnailClient();
    expect(await c.load('u3', isVideo: false), isNull);
    fail = false;
    expect(await c.load('u3', isVideo: false), _png);
  });
  test('client: cache capped at 60; oldest evicted', () async {
    var calls = 0;
    _setMock((call) async {
      calls++;
      return Uint8List.fromList([7]);
    });
    final c = ThumbnailClient();
    for (var i = 0; i < 65; i++) {
      await c.load('u$i', isVideo: false);
    }
    expect(c.cacheSize, ThumbnailClient.maxCachedEntries);
    await c.load('u0', isVideo: false);
    expect(calls, 66);
  });
  testWidgets('widget: placeholder while loading; fixed 64x64', (tester) async {
    final gate = Completer<Uint8List?>();
    await tester.pumpWidget(
      _wrap(_thumb('u-load', false, (u, {required isVideo}) => gate.future)),
    );
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });
  testWidgets('widget: play badge on video, not on photo', (tester) async {
    Future<Uint8List?> ok(String u, {required bool isVideo}) async => _png;
    await tester.pumpWidget(_wrap(_thumb('u-v', true, ok)));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.videocam_outlined), findsNothing);
    await tester.pumpWidget(_wrap(_thumb('u-p', false, ok)));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
  });
  for (final (video, icon, explode) in [
    (false, Icons.image_outlined, false),
    (true, Icons.videocam_outlined, true),
  ]) {
    testWidgets('widget: fallback video=$video explode=$explode', (
      tester,
    ) async {
      final loader = explode ? _boom : _null;
      await tester.pumpWidget(_wrap(_thumb('u-bad-$video', video, loader)));
      await tester.pumpAndSettle();
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    });
  }
  testWidgets('360dp: thumb+long name+Detected+Step, no overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _card360(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Detected: WEBP → Output: JPG'), findsOneWidget);
    expect(find.text('+1s Step'), findsOneWidget);
    final header = find.byWidgetPredicate(
      (w) =>
          w is Text &&
          (w.textSpan?.toPlainText().replaceAll('\u200B', '') ?? '') ==
              '#1 · FileName: $_orig',
    );
    expect(header, findsOneWidget);
    final thumb = tester.getRect(find.byType(PlanCardThumbnail));
    expect(thumb.size, const Size(64, 64));
    expect(thumb.left, lessThan(tester.getRect(header).left));
  });
}
