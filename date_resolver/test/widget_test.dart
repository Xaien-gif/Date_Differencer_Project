import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/main.dart';

void main() {
  testWidgets('Home screen renders waiting state and preset selectors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DateResolverApp());
    await tester.pumpAndSettle();

    expect(find.text('Date Resolver'), findsOneWidget);
    expect(find.text('Share images to Date Resolver.'), findsOneWidget);
    expect(find.text('Step'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Gap'), findsOneWidget);
    expect(find.text('DateResolver'), findsWidgets);
  });
}
