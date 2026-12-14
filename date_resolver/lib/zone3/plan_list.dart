import 'package:material_ui/material_ui.dart';
import '../zone1/media_item_model.dart';

/// Scrollable list of Zone 1 dry-run plan items (target name + assigned time).
class PlanListView extends StatelessWidget {
  final List<DryRunItem> plan;
  const PlanListView({super.key, required this.plan});

  static String formatTime(int sec) {
    final d = DateTime.fromMillisecondsSinceEpoch(sec * 1000);
    String p(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}:${p(d.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: plan.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = plan[index];
        return ListTile(
          title: Text(item.targetName),
          subtitle: Text('${item.originalName} -> ${formatTime(item.assignedTimeSec)}'),
        );
      },
    );
  }
}
