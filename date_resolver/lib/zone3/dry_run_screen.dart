import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'audit_screen.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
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

  const DryRunScreen({
    super.key,
    required this.plan,
    required this.settings,
    this.resolvedItems = const [],
    required this.targetFolderName,
    required this.bridge,
  });

  List<ExportItemRequest> _exportRequests() => plan
      .map(
        (item) => ExportItemRequest(
          uriString: item.uriString,
          originalName: item.originalName,
          targetName: item.targetName,
          assignedTimeSec: item.assignedTimeSec,
        ),
      )
      .toList();

  Future<void> _approve(BuildContext context) async {
    final audited = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AuditScreen(
          bridge: bridge,
          targetFolderName: targetFolderName,
          items: _exportRequests(),
          plan: plan,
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
            const SizedBox(height: 8),
            Expanded(
              child: plan.isEmpty
                  ? const Center(child: Text('No items to export.'))
                  : PlanListView(
                      plan: plan,
                      settings: settings,
                      resolvedItems: resolvedItems,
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
