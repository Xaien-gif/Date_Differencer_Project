import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:date_resolver/zone1/export_format.dart';
import 'package:date_resolver/zone3/export_format_selector.dart';
import 'package:date_resolver/zone3/folder_input.dart';
import 'package:date_resolver/zone3/home_recovery.dart';
import 'package:date_resolver/zone3/home_screen.dart';
import 'package:date_resolver/zone3/preserve_gps_toggle.dart';
import 'package:date_resolver/zone3/quality_slider.dart';
import 'package:date_resolver/zone3/recovery_models.dart';
import 'package:date_resolver/zone3/recovery_store.dart';
import 'package:date_resolver/zone3/timeline_preset_controls.dart';

Future<void> pumpTimeline(
  WidgetTester tester, {
  int? customStep,
  int? customGap,
  List<int?>? customs,
}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: TimelinePresetControls(
        stepSec: 1, pauseSec: 30, gapSec: 180,
        initialCustomStepSec: customStep, initialCustomGapSec: customGap,
        onStep: (_) {}, onPause: (_) {}, onGap: (_) {},
        onCustomStepChanged: (v) => customs?.add(v),
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('holder apply/snapshot round-trips every Q6 setting', () {
    final holder = HomeSettingsState()
      ..apply(const AppSettings(
        stepSec: 2, pauseSec: 40, gapSec: 300,
        customStepSec: 45, customPauseSec: 15, customGapSec: 240,
        folderName: 'Trips', recentFolders: ['Trips', 'Old'],
        preserveGps: true, exportFormat: ExportFormat.png, jpgQuality: 70,
        filenameLimit: 2, previewLimit: 3,
        customFilenameLimit: 9, customPreviewLimit: 11,
      ));
    final snap = holder.snapshot('  Beach  ');
    expect(snap.folderName, 'Beach');
    expect(snap.stepSec, 2);
    expect(snap.customGapSec, 240);
    expect(snap.recentFolders, ['Trips', 'Old']);
    expect(snap.preserveGps, isTrue);
    expect(snap.toMap()['exportFormat'], 'png');
    expect(snap.jpgQuality, 70);
    expect(holder.timeline.sessionPauseThresholdSec, 40);
    expect(holder.displayLimits.customPreviewLimit, 11);
    expect(const AppSettings().stepSec, 1); // locked V1 defaults
  });

  testWidgets('seeded customs: slider badges, Custom pills, remount seeds',
      (tester) async {
    await pumpTimeline(tester, customStep: 45, customGap: 240);
    expect(find.text('30s'), findsOneWidget); // Pause badge comes from props
    expect(find.text('45s'), findsNothing); // no "Custom 45s" chip in V4.1
    expect(find.text('Custom'), findsNWidgets(3));

    final customs = <int?>[];
    await pumpTimeline(tester, customs: customs);
    expect(find.text('30s'), findsOneWidget);
    await pumpTimeline(tester, customStep: 45, customs: customs);
    expect(find.text('30s'), findsOneWidget); // didUpdateWidget seed adopted
  });

  testWidgets('quality slider fires onChangeEnd once per drag', (tester) async {
    final changed = <int>[], ends = <int>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: QualitySlider(
          quality: 90,
          onChanged: changed.add,
          onChangeEnd: ends.add,
        ),
      ),
    ));
    await tester.drag(find.byType(Slider), const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(ends, hasLength(1));
    expect(ends.single, changed.last);
    expect(ends.single, lessThan(90));
  });

  testWidgets('folder typing and recent-chip taps report onChanged',
      (tester) async {
    final changed = <String>[];
    final controller = TextEditingController(text: 'DateResolver');
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: FolderInput(
          controller: controller,
          recentFolders: const ['OldTrip'],
          onSubmitted: (_) {},
          onChanged: changed.add,
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'Trips2026');
    await tester.pump();
    expect(changed.last, 'Trips2026');
    await tester.tap(find.widgetWithText(ActionChip, 'OldTrip'));
    await tester.pump();
    expect(controller.text, 'OldTrip');
    expect(changed.last, 'OldTrip');
  });

  testWidgets('Home restores saved settings on startup', (tester) async {
    SharedPreferences.setMockInitialValues({
      RecoveryStore.settingsKey: jsonEncode(const AppSettings(
        stepSec: 2, customStepSec: 45, folderName: 'Trips2026',
        recentFolders: ['Trips2026', 'OldTrip'], preserveGps: true,
        jpgQuality: 70,
      ).toMap()),
    });
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Trips2026');
    final controls =
        tester.widget<TimelinePresetControls>(find.byType(TimelinePresetControls));
    expect(controls.initialCustomStepSec, 45);
    expect(controls.stepSec, 2);
    expect(find.text('2s'), findsOneWidget); // Step slider badge = live value
    expect(tester.widget<PreserveGpsToggle>(find.byType(PreserveGpsToggle)).value,
        isTrue);
    expect(
        tester.widget<ExportFormatSelector>(find.byType(ExportFormatSelector)).quality,
        70);
  });

  // V4.1 Bug Fix 1: typing must NOT persist per keystroke. The folder
  // commits to recents+prefs only on submit (Enter), chip tap, or Review.
  testWidgets('Home saves GPS at once; folder commits only on submit',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
    final gpsSwitch = find.descendant(
        of: find.byType(PreserveGpsToggle), matching: find.byType(Switch));
    await tester.ensureVisible(gpsSwitch);
    await tester.tap(gpsSwitch);
    await tester.pumpAndSettle();
    Future<AppSettings?> load() =>
        tester.runAsync<AppSettings?>(() => RecoveryStore().loadSettings());
    var saved = await load();
    expect(saved, isNotNull);
    expect(saved!.preserveGps, isTrue);
    expect(saved.folderName, 'DateResolver'); // saved with GPS toggle
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Beach2026');
    await tester.pumpAndSettle();
    saved = await load(); // typing alone must not have saved
    expect(saved!.folderName, 'DateResolver');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    saved = await load();
    expect(saved!.folderName, 'Beach2026');
    expect(saved.recentFolders.first, 'Beach2026');
  });
}
