// Owner refinements 2026-12-15 at 360dp (real Roboto): subtitle hint,
// Full header line-1 start, slim badges, flush-right timestamps, Output
// file capped at Date modified width with intact extension, sheet pill.
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/zone1/media_item_model.dart';
import 'package:date_resolver/zone3/bridge_client.dart';
import 'package:date_resolver/zone3/bridge_models.dart';
import 'package:date_resolver/zone3/display_limits.dart';
import 'package:date_resolver/zone3/dry_run_screen.dart';
import 'package:date_resolver/zone3/plan_detail_row.dart';
import 'package:date_resolver/zone3/plan_display_format.dart';

class _FakeBridge implements BridgeClient {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

Future<void> _loadRoboto(WidgetTester tester) async {
  const base = r'C:\FlutterSDK\flutter\bin\cache\artifacts\material_fonts';
  await tester.runAsync(() async {
    for (final f in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']) {
      final bytes = await File('$base\\$f').readAsBytes();
      await (FontLoader('Roboto')..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
    }
  });
}

void main() {
  testWidgets('360dp refinements: subtitle, header, badges, grid', (tester) async {
    await _loadRoboto(tester);
    await tester.binding.setSurfaceSize(const Size(360, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const orig7 = 'a88237879fb8ad1665bc7ce58dd0af64.png';
    const target7 = 'a88237879fb8ad1665bc7ce58dd0af64.jpg';
    final base = DateTime(2026, 12, 15, 2, 35, 52).millisecondsSinceEpoch ~/ 1000;
    final plan = [
      for (var i = 0; i < 13; i++)
        DryRunItem(
          incomingOrder: i, uriString: 'content://secret/$i',
          originalName: i == 6 ? orig7 : 'f$i.png',
          targetName: i == 6 ? target7 : 'f$i.jpg',
          originalTimeSec: base + i, assignedTimeSec: base + i + (i == 6 ? 1 : 0),
          warningBadges: i == 6 ? const [WarningBadge.stepOffset] : const [],
        ),
    ];
    final resolved = ResolvedMediaItem(incomingOrder: 6, uriString: 'content://secret/6',
        originalName: orig7, dateModifiedSec: base + 6, mediaStoreId: 1000103041, realFormatHint: 'WEBP');
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Roboto'),
      home: DryRunScreen(plan: plan, settings: const TimelineSettings(),
          targetFolderName: 'DateResolver', bridge: _FakeBridge(),
          displayLimits: const DisplayLimits(previewLimit: 7), resolvedItems: [resolved]),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Rect g(Finder f) => tester.getRect(f);
    Finder plainText(String plain) => find.byWidgetPredicate((w) => w is Text &&
        ((w.data ?? w.textSpan?.toPlainText() ?? '').replaceAll('\u200B', '') == plain));

    // 1. Subtitle: tap icon + darker semibold hint, one compact line.
    final icon = find.byIcon(Icons.touch_app_outlined);
    expect(icon, findsOneWidget);
    final hintText = find.text('Showing 7 of 13 files · Tap any card for raw fields');
    expect(hintText, findsOneWidget);
    final hint = tester.widget<Text>(hintText);
    expect(hint.style?.color, Colors.grey.shade800);
    expect(hint.style?.fontWeight, FontWeight.w600);
    expect(g(icon).left, lessThan(g(hintText).left));
    expect(g(hintText).height, lessThan(20));

    // 2. Full header: filename starts on line 1, only the tail wraps.
    final header = find.byWidgetPredicate((w) => w is Text &&
        (w.textSpan?.toPlainText().replaceAll('\u200B', '') ?? '') == '#7 · FileName: $orig7');
    expect(header, findsOneWidget);
    final para = tester.renderObject<RenderParagraph>(header);
    TextBox boxFor(int s) => para.getBoxesForSelection(TextSelection(baseOffset: s, extentOffset: s + 1)).first;
    final numBox = boxFor(0); // '#'
    final nameBox = boxFor(15); // first filename char, after 'FileName: '
    final tailBox = boxFor(para.text.toPlainText().length - 1); // last char
    expect((nameBox.top - numBox.top).abs(), lessThan(2), reason: 'name on line 1');
    expect(tailBox.top, greaterThan(numBox.top + 10), reason: 'tail wraps to line 2');

    // 3. Warning badge pill height matches the Detected pill height.
    double pillHeight(String t) => tester.getSize(find.ancestor(
        of: find.text(t), matching: find.byType(Container)).first).height;
    final badgeH = pillHeight('+1s Step');
    final detectedH = pillHeight('Detected: WEBP → Output: JPG');
    expect((badgeH - detectedH).abs(), lessThan(2), reason: 'slim badge = pill height');
    expect(badgeH, lessThan(24));

    // 4a. Dates FLUSH RIGHT (owner 2026-12-15): aligned, untruncated, +1s
    // inline with right edge (+6dp padding) at content right edge 335.
    // .first = Original time row (same string also in Date modified grid).
    final origR = g(find.text('Dec 15, 2026 · 02:35:58 AM').first);
    final resR = g(find.text('Dec 15, 2026 · 02:35:59 AM'));
    final pillR = g(find.text('+1s'));
    expect((origR.left - resR.left).abs(), lessThan(1.5));
    expect(resR.width, greaterThan(150), reason: 'timestamp not truncated');
    expect(pillR.left, greaterThan(resR.right));
    expect((pillR.center.dy - resR.center.dy).abs(), lessThan(5));
    expect((pillR.right + 6 - 335).abs(), lessThan(2.5), reason: 'flush right, no dead gap');

    // 4b/5. Right column at right edge; Output file capped at Date modified
    // width (wrap ends at its `AM` end); `.jpg` never split across lines.
    expect(g(find.text('Source MediaStore ID').at(6)).left, greaterThan(200),
        reason: 'right column near right edge');
    final outFinder = plainText(target7);
    expect(outFinder, findsOneWidget);
    final outR = g(outFinder);
    final dateModR = g(find.text('Dec 15, 2026 · 02:35:58 AM').last);
    expect(outR.right, lessThanOrEqualTo(dateModR.right + 4),
        reason: 'Output file wraps within Date modified width (AM end)');
    expect(outR.width, greaterThan(140));
    final outPara = tester.renderObject<RenderParagraph>(outFinder);
    final outLen = outPara.text.toPlainText().length;
    final extTops = [for (var i = outLen - 4; i < outLen; i++)
      outPara.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1)).first.top];
    expect(extTops.every((t) => (t - extTops.first).abs() < 2), isTrue,
        reason: '.jpg intact on one line (card)');

    // 6. Sheet row: +2s pill inline beside Resolved time, date intact.
    await tester.pumpWidget(MaterialApp(theme: ThemeData(fontFamily: 'Roboto'),
      home: const Scaffold(body: Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: PlanRow('Resolved time', 'Dec 15, 2026 · 02:35:55 AM', bold: true, pillText: '+2s')))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final sheetDate = g(find.text('Dec 15, 2026 · 02:35:55 AM'));
    final sheetPill = g(find.text('+2s'));
    expect(sheetPill.left, greaterThan(sheetDate.right));
    expect((sheetPill.center.dy - sheetDate.center.dy).abs(), lessThan(5));
    expect(sheetDate.width, greaterThan(140), reason: 'sheet timestamp not truncated');

    // 7. Sheet Output file: full name wraps over 2 lines, `.jpg` intact.
    await tester.pumpWidget(MaterialApp(theme: ThemeData(fontFamily: 'Roboto'),
      home: Scaffold(body: Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: PlanRow('Output file', breakableFilename(target7), valueMaxLines: 2)))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final sheetOut = plainText(target7);
    expect(sheetOut, findsOneWidget);
    final sheetPara = tester.renderObject<RenderParagraph>(sheetOut);
    final sheetLen = sheetPara.text.toPlainText().length;
    TextBox sheetBox(int i) =>
        sheetPara.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1)).first;
    expect(sheetBox(sheetLen - 1).top, greaterThan(sheetBox(0).top + 10),
        reason: 'sheet filename wraps to line 2 (not ellipsized)');
    final sheetExtTops = [for (var i = sheetLen - 4; i < sheetLen; i++) sheetBox(i).top];
    expect(sheetExtTops.every((t) => (t - sheetExtTops.first).abs() < 2), isTrue,
        reason: '.jpg intact on one line (sheet)');
  });
}
