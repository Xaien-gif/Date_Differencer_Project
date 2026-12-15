import 'package:material_ui/material_ui.dart';

import 'bridge_models.dart';

/// Top Export Audit summary card (owner redesign 2026-12-15): progress
/// while running, then exported count, folder pill, and stat pills.
class AuditSummary extends StatelessWidget {
  final ExportProgress progress;
  final int fallbackTotal;
  final bool running;
  final ExportResult? result;
  final String targetFolderName;

  const AuditSummary({
    super.key,
    required this.progress,
    required this.fallbackTotal,
    required this.running,
    this.result,
    this.targetFolderName = 'DateResolver',
  });

  @override
  Widget build(BuildContext context) {
    final total = progress.total > 0 ? progress.total : fallbackTotal;
    final value = total > 0 ? (progress.current / total).clamp(0.0, 1.0) : null;
    final done = running ? null : result;
    final succeeded = done?.succeededCount ?? 0;
    final failed = done?.failedCount ?? 0;
    // Truthful header (V2.4 Option 2): never a green check on failure.
    final title = running
        ? 'Exporting ${progress.current}/$total files'
        : done == null || failed == 0
            ? '$total Files Exported'
            : succeeded == 0
                ? 'Export Failed (0 of $total Exported)'
                : '$succeeded of $total Files Exported ($failed Failed)';
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: failed > 0 ? (succeeded == 0 ? Colors.red.shade600 : Colors.amber.shade700) : Colors.green.shade600,
                  child: running
                      ? Padding(
                          padding: const EdgeInsets.all(13),
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      : Icon(failed == 0 ? Icons.check : succeeded == 0 ? Icons.close : Icons.warning_amber_rounded, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _folderPill(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (running) ...[
              Text('Exporting... ${progress.current}/$total'),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: value),
            ] else if (done != null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _pill(
                    '${done.succeededCount} Succeeded',
                    Colors.green.shade100,
                    Colors.green.shade900,
                    Icons.check,
                  ),
                  _pill(
                    '${done.warningCount} Warnings',
                    Colors.grey.shade200,
                    Colors.grey.shade800,
                    null,
                  ),
                  _pill(
                    '${done.failedCount} Failed',
                    done.failedCount > 0
                        ? Colors.red.shade100
                        : Colors.grey.shade200,
                    done.failedCount > 0
                        ? Colors.red.shade900
                        : Colors.grey.shade800,
                    done.failedCount > 0 ? Icons.error_outline : null,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _folderPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.folder_outlined, size: 16),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Pictures/$targetFolderName/',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label, Color bg, Color fg, IconData? icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
          ],
          Text(label, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
