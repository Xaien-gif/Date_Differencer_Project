// lib/zone3/dry_run_screen.dart
import 'package:material_ui/material_ui.dart';

import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import 'audit_screen.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'dry_run_header_card.dart';
import 'export_format_selector.dart';
import 'plan_list.dart';

/// Dry-run preview (Chat 5 Approve gate).
/// Shows the Zone 1 plan only. Writes ZERO files until Approve.
class DryRunScreen extends StatelessWidget {
  final List<DryRunItem> plan;
  final TimelineSettings settings;
  final List<ResolvedMediaItem> resolvedItems;
  final String targetFolderName;
  final BridgeClient bridge;
  final DisplayLimits displayLimits;
  final bool preserveGps;
  final bool preservePhotoDetails;
  final ExportFormat exportFormat;
  final int jpgQuality;
  final int batchProgressOffset;
  final ValueChanged<int>? onBatchProgress;
  final VoidCallback? onBatchFinished;

  const DryRunScreen({
    super.key,
    required this.plan,
    required this.settings,
    this.resolvedItems = const [],
    required this.targetFolderName,
    required this.bridge,
    this.displayLimits = const DisplayLimits(),
    this.preserveGps = false,
    this.preservePhotoDetails = true,
    this.exportFormat = ExportFormat.jpg,
    this.jpgQuality = 90,
    this.batchProgressOffset = 0,
    this.onBatchProgress,
    this.onBatchFinished,
  });

  List<ExportItemRequest> _exportRequests() => exportRequestsFor(
    plan,
    preserveGps: preserveGps,
    preservePhotoDetails: preservePhotoDetails,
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
          progressOffset: batchProgressOffset,
          onProgress: onBatchProgress,
          onFinished: onBatchFinished,
        ),
      ),
    );
    if (audited == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final headerCard = DryRunHeaderCard(
      itemCount: plan.length,
      targetFolderName: targetFolderName,
      exportSummary: exportSummaryText(
        exportFormat,
        jpgQuality,
        hasJpgOriginal: batchHasJpgOriginal(resolvedItems),
      ),
      previewLimit: displayLimits.previewLimit,
    );
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: 56,
        scrolledUnderElevation: 0,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.primary.withAlpha(40)),
          ),
          child: Text(
            'Dry Run Preview',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: plan.isEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),
                          headerCard,
                          const Expanded(
                            child: Center(child: Text('No items to export.')),
                          ),
                        ],
                      )
                    : PlanListView(
                        plan: plan,
                        settings: settings,
                        resolvedItems: resolvedItems,
                        displayLimits: displayLimits,
                        padding: const EdgeInsets.only(top: 6, bottom: 10),
                        header: headerCard,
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
      ),
    );
  }
}