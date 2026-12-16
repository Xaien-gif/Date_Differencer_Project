// test/zone3/v41_home_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:date_resolver/zone3/folder_input.dart';
import 'package:date_resolver/zone3/home_bottom_bar.dart';
import 'package:date_resolver/zone3/home_screen.dart';
import 'package:date_resolver/zone3/home_slider_row.dart';
import 'package:date_resolver/zone3/source_queue_card.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('360dp Home: sections render without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // Infinix Smart 8 width guard
    expect(find.text('Waiting for shared images'), findsOneWidget);
    expect(find.text('Timing Rules'), findsOneWidget);
    expect(find.text('Display Limiters'), findsOneWidget);
    expect(find.text('Export Format'), findsOneWidget);
    expect(find.text('File Destination'), findsOneWidget);
    expect(find.text('Saved inside Pictures/'), findsOneWidget);
    expect(find.text('Review Dry Run'), findsOneWidget); // pinned CTA
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('Source Queue: empty and active states (Q8)', (tester) async {
    Widget card(int n) => _wrap(
      SourceQueueCard(
        fileCount: n,
        status: '',
        showStatus: false,
        buttons: const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(card(0));
    expect(find.text('Waiting for shared images'), findsOneWidget);
    expect(find.text('Share from gallery, or add below'), findsOneWidget);
    await tester.pumpWidget(card(1));
    expect(find.text('1 file selected'), findsOneWidget);
    expect(find.text('Ready to resolve dates'), findsOneWidget);
    await tester.pumpWidget(card(8));
    expect(find.text('8 files selected'), findsOneWidget);
  });

  testWidgets('blank folder: hint shows, CTA disabled (Q10)', (tester) async {
    final controller = TextEditingController(text: 'Trips');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _wrap(
        FolderInput(
          controller: controller,
          recentFolders: const ['Trips'],
          onSubmitted: (_) {},
        ),
      ),
    );
    expect(find.text('Input folder name please'), findsNothing);
    controller.clear();
    await tester.pump();
    expect(find.text('Input folder name please'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(const HomeBottomBar(enabled: false, onPressed: null)),
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.pumpWidget(
      _wrap(HomeBottomBar(enabled: true, onPressed: () {})),
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('Home: clearing folder shows hint; empty queue = no hint', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Input folder name please'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.ensureVisible(find.byType(TextField));
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Input folder name please'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('slider row commits only on drag end (60fps rule)', (
    tester,
  ) async {
    final commits = <double>[];
    await tester.pumpWidget(
      _wrap(
        HomeSliderRow(
          title: 'Step',
          subtitle: 'Time added between each photo.',
          value: 30,
          min: 1,
          max: 60,
          divisions: 59,
          badgeLabel: (v) => '${v.round()}s',
          minLabel: '1s',
          maxLabel: '60s',
          onCommit: commits.add,
        ),
      ),
    );
    expect(find.text('30s'), findsOneWidget);
    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(45);
    await tester.pump();
    expect(find.text('45s'), findsOneWidget);
    expect(commits, isEmpty);
    slider.onChangeEnd!(45);
    await tester.pump();
    expect(commits, [45.0]);
  });

  test('nextRecentFolders caps at 6, newest first', () {
    expect(
      nextRecentFolders(const ['A', 'B', 'C', 'D', 'E', 'F'], 'G'),
      ['G', 'A', 'B', 'C', 'D', 'E'],
    );
    expect(nextRecentFolders(const ['A', 'B', 'C', 'D'], 'C'), [
      'C',
      'A',
      'B',
      'D',
    ]);
    const current = ['A'];
    expect(identical(nextRecentFolders(current, '  '), current), isTrue);
    expect(nextRecentFolders(const [], ' X '), ['X']);
  });
}