import 'package:material_ui/material_ui.dart';
import 'bridge_models.dart';

/// Export progress bar plus succeeded/warnings/failed counts for Audit.
class AuditSummary extends StatelessWidget {
  final ExportProgress progress;
  final int fallbackTotal;
  final bool running;
  final ExportResult? result;

  const AuditSummary({
    super.key,
    required this.progress,
    required this.fallbackTotal,
    required this.running,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final total = progress.total > 0 ? progress.total : fallbackTotal;
    final value = total > 0 ? (progress.current / total).clamp(0.0, 1.0) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(running
            ? 'Exporting... ${progress.current}/$total'
            : 'Export complete: ${progress.current}/$total'),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: value),
        const SizedBox(height: 8),
        if (result != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(spacing: 16, children: [
              Text('Succeeded: ${result!.succeededCount}'),
              Text('Warnings: ${result!.warningCount}'),
              Text('Failed: ${result!.failedCount}'),
            ]),
          ),
      ],
    );
  }
}
