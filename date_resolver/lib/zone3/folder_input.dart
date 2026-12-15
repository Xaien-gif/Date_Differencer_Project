import 'package:material_ui/material_ui.dart';

/// Pure recent-folders update: newest first, de-duplicated, capped at 5.
/// Returns [current] unchanged when [name] is blank after trimming.
List<String> nextRecentFolders(List<String> current, String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return current;
  return [
    trimmed,
    ...current.where((f) => f != trimmed),
  ].take(5).toList();
}

/// Export folder text field (inside Pictures/) plus recent-folder chips.
class FolderInput extends StatelessWidget {
  final TextEditingController controller;
  final List<String> recentFolders;
  final ValueChanged<String> onSubmitted;

  const FolderInput({
    super.key,
    required this.controller,
    required this.recentFolders,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          decoration:
              const InputDecoration(labelText: 'Export folder (in Pictures/)'),
          onSubmitted: onSubmitted,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: recentFolders
              .map((f) => ActionChip(
                    label: Text(f),
                    onPressed: () => controller.text = f,
                  ))
              .toList(),
        ),
      ],
    );
  }
}
