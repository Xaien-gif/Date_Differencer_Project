import 'package:material_ui/material_ui.dart';

import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import 'audit_screen.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'export_format_selector.dart';
import 'plan_list.dart';

/// Dry-run preview (Chat 5 Approve gate).
///
/// Shows the Zone 1 plan only. Writes ZERO files: [BridgeClient.exportItems]
/// is called inside [AuditScreen], reached only from the Approve button.
/// Back/Edit simply pops back to Home with the previous settings intact.
class DryRunScreen extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;

  /// Zone 2 resolved items for MediaStore ID / modified sec / format display.
  final List<ResolvedMediaItem> resolvedItems;
  final String targetFolderName;
  final BridgeClient bridge;
  final DisplayLimits displayLimits;

  /// V2.2 GPS copy switch from Home (default OFF = strip GPS, V1 behaviour).
  final bool preserveGps;

  /// V2.3 format/quality from Home (read-only here; change via Back/Edit).
  final ExportFormat exportFormat;
  final int jpgQuality;

  const DryRunScreen({
    super.key,
    required this.plan,
    required this.settings,
    this.resolvedItems = const [],
    required this.targetFolderName,
    required this.bridge,
    this.displayLimits = const DisplayLimits(),
    this.preserveGps = false,
    this.exportFormat = ExportFormat.jpg,
    this.jpgQuality = 90,
  });

  List<ExportItemRequest> _exportRequests() => exportRequestsFor(
        plan,
        preserveGps: preserveGps,
        exportFormat: exportFormat,
        jpgQuality: jpgQuality,
      );

  Future<void> _approve(BuildContext context) async {
    final audited = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuditScreen(
          bridge: bridge,
          targetFolderName: targetFolderName,
          items: _exportRequests(),
          plan: plan,
          displayLimits: displayLimits,
        ),
      ),
    );
    // Audit Done pops with true; tell Home this batch is finished.
    if (audited == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dry Run Preview')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${plan.length} item(s) -> Pictures/$targetFolderName/',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              'No files have been written yet. Originals are read-only.',
            ),
            Text(
              exportSummaryText(exportFormat, jpgQuality, hasJpgOriginal: batchHasJpgOriginal(resolvedItems)),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: plan.isEmpty
                  ? const Center(child: Text('No items to export.'))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Single top hint (owner redesign 2026-12-15):
                        // "Showing X of Y files · Tap any card for raw
                        // fields" — replaces the per-card footer hint.
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.touch_app_outlined,
                                size: 15,
                                color: Colors.grey.shade800,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  previewHintText(
                                    plan.length,
                                    displayLimits.previewLimit,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Colors.grey.shade800,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: PlanListView(
                            plan: plan,
                            settings: settings,
                            resolvedItems: resolvedItems,
                            displayLimits: displayLimits,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Back / Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: plan.isEmpty ? null : () => _approve(context),
                    child: const Text('Approve Export'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
