import 'package:material_ui/material_ui.dart';
import 'bridge_models.dart';

/// Per-file audit list: result logs when done, pending requests while running.
class AuditFileList extends StatelessWidget {
  final List<ExportFileLog> logs;
  final List<ExportItemRequest> requests;

  const AuditFileList({super.key, required this.logs, required this.requests});

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return ListView.separated(
        itemCount: requests.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) => ListTile(
          title: Text(requests[i].targetName),
          subtitle: Text('${requests[i].originalName} - waiting'),
        ),
      );
    }
    return ListView.separated(
      itemCount: logs.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => _tile(logs[i]),
    );
  }

  Widget _tile(ExportFileLog log) {
    final ok = log.status == 'success';
    final reason = [
      if (log.errorCode != null) log.errorCode!,
      if (log.reason != null) log.reason!,
    ].join(' ');
    return ListTile(
      leading: Icon(ok ? Icons.check_circle : Icons.cancel,
          color: ok ? Colors.green : Colors.red),
      title: Text(log.targetName),
      subtitle: Text(
        '${log.originalName} - ${ok ? 'Success' : 'Failed'}'
        '${reason.isEmpty ? '' : ' [$reason]'}',
      ),
    );
  }
}
