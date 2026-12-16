import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'dry_run_screen.dart';
import 'recovery_models.dart';
import 'recovery_store.dart';

/// Home -> Dry Run navigation (V2.3 extraction so `home_screen.dart`
/// stays under the 170-line cap). Writes no files: registers the
/// folder via [onFolder], pushes [DryRunScreen], and calls [onExported]
/// only when the batch was approved and exported (Dry Run pops `true`).
/// V2.4: when a store + frozen [batchSettings] snapshot are given, the
/// interrupted-batch snapshot is saved BEFORE the push (covers a kill
/// while waiting on Dry Run) and kept in sync by Audit callbacks.
Future<void> reviewPlan(
  BuildContext context, {
  required List<DryRunItem> plan,
  required TimelineSettings settings,
  required List<ResolvedMediaItem> resolvedItems,
  required String folderText,
  required BridgeClient bridge,
  required DisplayLimits displayLimits,
  required bool preserveGps, bool preservePhotoDetails = true,
  required ExportFormat exportFormat,
  required int jpgQuality,
  required ValueChanged<String> onFolder,
  required VoidCallback onExported,
  AppSettings? batchSettings,
  RecoveryStore? recoveryStore,
}) async {
  final trimmed = folderText.trim();
  if (trimmed.isEmpty) return; // Pinned CTA already disables; depth guard.
  onFolder(trimmed);
  final navigator = Navigator.of(context);
  if (recoveryStore != null && batchSettings != null) {
    await recoveryStore.saveBatch(
      InterruptedBatch(resolvedItems: resolvedItems, settings: batchSettings),
    );
  }
  final exported = await navigator.push<bool>(
    MaterialPageRoute(
      builder: (_) => DryRunScreen(
        plan: plan,
        settings: settings,
        resolvedItems: resolvedItems,
        targetFolderName: trimmed,
        bridge: bridge,
        displayLimits: displayLimits,
        preserveGps: preserveGps, preservePhotoDetails: preservePhotoDetails,
        exportFormat: exportFormat,
        jpgQuality: jpgQuality,
        onBatchProgress: recoveryStore == null
            ? null
            : (c) => unawaited(recoveryStore.updateBatchProgress(c)),
        onBatchFinished: recoveryStore == null
            ? null
            : () => unawaited(recoveryStore.clearBatch()),
      ),
    ),
  );
  if (exported == true) onExported();
}
