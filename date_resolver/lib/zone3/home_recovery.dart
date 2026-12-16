// V2.4 Home recovery helpers (Zone 3 only): mutable holder for all
// persisted Home settings (keeps `home_screen.dart` under the cap),
// settings restore, and the interrupted-batch notice. Option 2: a
// batch saved before the process died cannot be resumed (Android
// expires the temporary gallery permissions), so startup shows an
// honest notice and clears the stale snapshot — see
// `recovery_prompt.dart`. Settings persistence is unaffected.
import 'package:material_ui/material_ui.dart';
import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import 'display_limits.dart';
import 'recovery_models.dart';
import 'recovery_prompt.dart';
import 'recovery_store.dart';

/// Mutable holder for every persisted Home setting (owner Q6).
/// Defaults match the locked V1 first-run behaviour exactly.
class HomeSettingsState {
  int stepSec = 1, pauseSec = 30, gapSec = 180;
  int? customStepSec, customPauseSec, customGapSec;
  List<String> recentFolders = const ['DateResolver'];
  DisplayLimits displayLimits = const DisplayLimits();
  bool preserveGps = false; bool preservePhotoDetails = true;
  ExportFormat exportFormat = ExportFormat.jpg;
  int jpgQuality = 90;

  TimelineSettings get timeline => TimelineSettings(stepOffsetSec: stepSec,
      sessionPauseThresholdSec: pauseSec, batchGapSec: gapSec);

  void apply(AppSettings s) {
    stepSec = s.stepSec; pauseSec = s.pauseSec; gapSec = s.gapSec;
    customStepSec = s.customStepSec; customPauseSec = s.customPauseSec;
    customGapSec = s.customGapSec; recentFolders = s.recentFolders;
    displayLimits = s.displayLimits; preserveGps = s.preserveGps; preservePhotoDetails = s.preservePhotoDetails;
    exportFormat = s.exportFormat; jpgQuality = s.jpgQuality;
  }

  /// Immutable snapshot for persistence / a frozen batch. Blank
  /// folder text means the default folder (same rule as review).
  AppSettings snapshot(String folderText) {
    final trimmed = folderText.trim();
    return AppSettings(
      stepSec: stepSec, pauseSec: pauseSec, gapSec: gapSec,
      customStepSec: customStepSec, customPauseSec: customPauseSec,
      customGapSec: customGapSec, recentFolders: recentFolders,
      folderName: trimmed.isEmpty ? 'DateResolver' : trimmed,
      preserveGps: preserveGps, preservePhotoDetails: preservePhotoDetails, exportFormat: exportFormat, jpgQuality: jpgQuality,
      filenameLimit: displayLimits.filenameLimit, previewLimit: displayLimits.previewLimit,
      customFilenameLimit: displayLimits.customFilenameLimit,
      customPreviewLimit: displayLimits.customPreviewLimit,
    );
  }
}

/// Loads saved settings (if any) and hands them to [apply].
Future<void> restoreHomeSettings(
  RecoveryStore store,
  void Function(AppSettings) apply,
) async {
  final saved = await store.loadSettings();
  if (saved != null) apply(saved);
}

/// Startup check: if an interrupted batch is saved, show the honest
/// notice, then clear the stale snapshot so the app opens clean
/// (any fresh share already loaded on Home is untouched). A batch
/// with nothing remaining was killed after its last item but
/// before cleanup, so it is cleared quietly without the notice.
Future<void> maybeShowInterruptedNotice(
  BuildContext context, {
  required RecoveryStore store,
}) async {
  final batch = await store.loadBatch();
  if (batch == null) return;
  if (batch.remaining <= 0) {
    await store.clearBatch();
    return;
  }
  if (!context.mounted) return;
  await showInterruptedNotice(context);
  await store.clearBatch();
}
