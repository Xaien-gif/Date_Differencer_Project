// lib/zone3/dry_run_header_card.dart
import 'package:material_ui/material_ui.dart';

import 'dry_run_preview_hint.dart';
import 'home_section_card.dart';

/// Compact Dry Run summary card (scrolls with the preview list):
/// folder badge + target path, shield + read-only/export lines,
/// tight 12dp divider, and tap-hint row.
class DryRunHeaderCard extends StatelessWidget {
  final int itemCount;
  final String targetFolderName;
  final String exportSummary;
  final int? previewLimit;

  const DryRunHeaderCard({
    super.key,
    required this.itemCount,
    required this.targetFolderName,
    required this.exportSummary,
    this.previewLimit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unit = itemCount == 1 ? 'item' : 'items';
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: HomeSectionCard.outlinedShape(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const HomeIconBadge(icon: Icons.folder_outlined, size: 32),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$itemCount $unit → Pictures/$targetFolderName/',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No files have been written yet. Originals are read-only.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exportSummary,
                        style: TextStyle(fontSize: 12, color: scheme.outline),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 12),
            previewHintRow(
              context,
              itemCount,
              previewLimit,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}