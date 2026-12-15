import 'package:material_ui/material_ui.dart';

import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'dry_run_screen.dart';

/// Home -> Dry Run navigation (V2.3 extraction so `home_screen.dart`
/// stays under the 170-line cap). Writes nothing itself: registers the
/// folder via [onFolder], pushes [DryRunScreen], and calls [onExported]
/// only when the batch was approved and exported (Dry Run pops `true`).
Future<void> reviewPlan(
  BuildContext context, {
  required List<DryRunItem> plan,
  required TimelineSettings settings,
  required List<ResolvedMediaItem> resolvedItems,
  required String folderText,
  required BridgeClient bridge,
  required DisplayLimits displayLimits,
  required bool preserveGps,
  required ExportFormat exportFormat,
  required int jpgQuality,
  required ValueChanged<String> onFolder,
  required VoidCallback onExported,
}) async {
  final trimmed = folderText.trim();
  final folder = trimmed.isEmpty ? 'DateResolver' : trimmed;
  onFolder(folder);
  final exported = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => DryRunScreen(
        plan: plan,
        settings: settings,
        resolvedItems: resolvedItems,
        targetFolderName: folder,
        bridge: bridge,
        displayLimits: displayLimits,
        preserveGps: preserveGps,
        exportFormat: exportFormat,
        jpgQuality: jpgQuality,
      ),
    ),
  );
  if (exported == true) onExported();
}
