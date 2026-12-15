// Phase C tweaks (owner 2026-12-15): Full = complete name; +Ns pill inline
// beside Resolved time at 360dp, dates flush right. Real Roboto (Ahem ~2x).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/display_limits.dart';
import 'package:date_resolver/zone3/plan_card.dart';

int _sec(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

PlanCard _card({
  required int index,
  required String originalName,
  required String targetName,
  required int baseSec,
  required int shiftSec,
}) {
  return PlanCard(
    index: index,
    item: DryRunItem(
      incomingOrder: index,
      uriString: 'content://secret/$index',
      originalName: originalName,
      targetName: targetName,
      originalTimeSec: baseSec,
      assignedTimeSec: baseSec + shiftSec,
    ),
    resolved: ResolvedMediaItem(
      incomingOrder: index,
      uriString: 'content://secret/$index',
      originalName: originalName,
      dateModifiedSec: baseSec,
      mediaStoreId: 100000 + index,
      realFormatHint: 'WEBP',
    ),
    settings: const TimelineSettings(),
    filenameLimit: null, // Full
  );
}

Future<void> _loadRoboto(WidgetTester tester) async {
  const base = r'C:\FlutterSDK\flutter\bin\cache\artifacts\material_fonts';
  await tester.runAsync(() async {
    for (final f in [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
    ]) {
      final bytes = await File('$base\\$f').readAsBytes();
      final loader = FontLoader('Roboto')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
  });
}

/// Pill inline right after Resolved timestamp, both timestamps share one
/// left edge, full-length render (bold Roboto ~169dp), block flush right.
void _expectInline(
  WidgetTester tester,
  String originalText,
  String resolvedText,
  String pillText,
) {
  final o = tester.getRect(find.text(originalText).first);
  final r = tester.getRect(find.text(resolvedText));
  final p = tester.getRect(find.text(pillText));
  expect((o.left - r.left).abs(), lessThan(1.5), reason: 'timestamps aligned');
  expect(p.left, greaterThan(r.right), reason: 'pill beside timestamp');
  expect(
    (p.center.dy - r.center.dy).abs(),
    lessThan(5),
    reason: 'pill on same line as Resolved time',
  );
  expect(r.width, greaterThan(150), reason: 'full timestamp rendered');
  expect(r.width, lessThan(200), reason: 'timestamp not truncated/squeezed');
  // Flush right: pill text right + 6dp pill padding = card content right
  // edge 335 (16 screen + 1 border + 8 padding, 310dp content box).
  expect((p.right + 6 - 335).abs(), lessThan(2.5), reason: 'flush right');
}

void main() {
  test('limitFilename: Full returns the complete name verbatim', () {
    const long = 'f48f0793abc1234567890def12345671aa2af.png';
    expect(limitFilename(long, null), long);
    expect(limitFilename(long, 0), long);
    // Presets/Custom unchanged: N stem chars + ... + intact extension.
    expect(limitFilename(long, 15), 'f48f0793abc1234...png');
    expect(limitFilename(long, 5), 'f48f0...png');
  });

  testWidgets('360dp: Full names wrap complete, +9s/+10m pills inline', (
    tester,
  ) async {
    await _loadRoboto(tester);
    await tester.binding.setSurfaceSize(const Size(360, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const orig1 = 'f48f0793abc1234567890def12345671aa2af.png';
    const target1 = 'f48f0793abc1234567890def12345671aa2af.jpg';
    const orig2 = 'd701648c11223344556677889900aa682abb.png';
    const target2 = 'd701648c11223344556677889900aa682abb.jpg';
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _card(
                  index: 0,
                  originalName: orig1,
                  targetName: target1,
                  baseSec: _sec(DateTime(2026, 12, 15, 2, 35, 52)),
                  shiftSec: 9,
                ),
                const SizedBox(height: 12),
                _card(
                  index: 1,
                  originalName: orig2,
                  targetName: target2,
                  baseSec: _sec(DateTime(2026, 9, 30, 12, 59, 59)),
                  shiftSec: 600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Full: complete names; ZWSP break points stripped for exact compare.
    Finder header(String plain) => find.byWidgetPredicate(
      (w) =>
          w is Text &&
          (w.textSpan?.toPlainText().replaceAll('\u200B', '') ?? '') == plain,
    );
    Finder plainText(String plain) => find.byWidgetPredicate((w) => w is Text &&
        ((w.data ?? w.textSpan?.toPlainText() ?? '').replaceAll('\u200B', '') == plain));
    expect(header('#1 · FileName: $orig1'), findsOneWidget);
    expect(header('#2 · FileName: $orig2'), findsOneWidget);
    expect(plainText(target1), findsOneWidget);
    expect(plainText(target2), findsOneWidget);

    // 360dp inline pills, aligned timestamps, nothing truncated.
    _expectInline(
      tester,
      'Dec 15, 2026 · 02:35:52 AM',
      'Dec 15, 2026 · 02:36:01 AM',
      '+9s',
    );
    _expectInline(
      tester,
      'Sep 30, 2026 · 12:59:59 PM',
      'Sep 30, 2026 · 01:09:59 PM',
      '+10m',
    );
  });
}
