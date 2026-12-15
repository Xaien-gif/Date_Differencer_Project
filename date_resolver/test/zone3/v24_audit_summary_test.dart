// V2.4 Option 2: AuditSummary header must be truthful — green check
// only when nothing failed, amber on partial success, red on total
// failure (regression: 0 succeeded / 9 failed showed a green check
// and "9 Files Exported").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:date_resolver/zone3/audit_summary.dart';
import 'package:date_resolver/zone3/bridge_models.dart';

Future<void> pumpSummary(WidgetTester tester, ExportResult result, int total) =>
    tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AuditSummary(
          progress: ExportProgress(current: total, total: total),
          fallbackTotal: total,
          running: false,
          result: result,
        ),
      ),
    ));

Color avatarColor(WidgetTester tester) =>
    tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundColor!;

void main() {
  testWidgets('all succeeded: green check, "N Files Exported"', (tester) async {
    await pumpSummary(
        tester,
        const ExportResult(succeededCount: 3, warningCount: 0, failedCount: 0, fileLogs: []),
        3);
    expect(find.text('3 Files Exported'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(avatarColor(tester), Colors.green.shade600);
  });

  testWidgets('partial success: amber warning, "X of Y ... (Z Failed)"',
      (tester) async {
    await pumpSummary(
        tester,
        const ExportResult(succeededCount: 2, warningCount: 0, failedCount: 1, fileLogs: []),
        3);
    expect(find.text('2 of 3 Files Exported (1 Failed)'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(avatarColor(tester), Colors.amber.shade700);
  });

  testWidgets('total failure: red error, "Export Failed (0 of N Exported)"',
      (tester) async {
    await pumpSummary(
        tester,
        const ExportResult(succeededCount: 0, warningCount: 0, failedCount: 9, fileLogs: []),
        9);
    expect(find.text('Export Failed (0 of 9 Exported)'), findsOneWidget);
    expect(find.text('9 Files Exported'), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(avatarColor(tester), Colors.red.shade600);
    expect(find.textContaining('0 Succeeded'), findsOneWidget);
    expect(find.textContaining('9 Failed'), findsOneWidget);
  });
}
