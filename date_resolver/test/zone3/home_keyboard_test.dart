import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:date_resolver/main.dart';

void main() {
  testWidgets('Home scrolls so folder field stays reachable (keyboard-safe)',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const DateResolverApp());
    await tester.pumpAndSettle();

    // Short screen (like keyboard open): page must scroll, not overflow.
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();

    final rect = tester.getRect(field);
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(600));

    await tester.enterText(field, 'MyFolder');
    expect(find.text('MyFolder'), findsOneWidget);
  });
}
