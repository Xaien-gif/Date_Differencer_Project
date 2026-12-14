import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/main.dart';

void main() {
  testWidgets('Zone 2B temporary hook renders waiting screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Date Resolver — Zone 2B Test'), findsOneWidget);
    expect(find.text('Refresh'), findsOneWidget);
  });
}