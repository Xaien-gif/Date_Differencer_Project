// lib/zone3/folder_input.dart
import 'package:material_ui/material_ui.dart';

import 'home_section_card.dart';

/// Pure recent-folders update (V4.1): newest first, de-duplicated,
/// capped at 6. Returns [current] unchanged when [name] is blank.
List<String> nextRecentFolders(List<String> current, String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return current;
  return [trimmed, ...current.where((f) => f != trimmed)].take(6).toList();
}

/// V4.1 File Destination card: soft-tinted "Pictures /" input with a
/// clear (×) button, friendly blank hint, and outlined recent-folder
/// chips (max 6). Typing only reports through [onChanged] (local UI:
/// hint + pinned CTA) — persistence happens on submit (Enter),
/// chip tap, or Review tap via [onSubmitted], NEVER per keystroke.
class FolderInput extends StatefulWidget {
  final TextEditingController controller;
  final List<String> recentFolders;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<String>? onChanged;

  const FolderInput({
    super.key,
    required this.controller,
    required this.recentFolders,
    required this.onSubmitted,
    this.onChanged,
  });

  @override
  State<FolderInput> createState() => _FolderInputState();
}

class _FolderInputState extends State<FolderInput> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(FolderInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
    widget.onChanged?.call(widget.controller.text);
  }

  void _pickRecent(String name) {
    widget.controller.text = name; // listener reports via onChanged
    widget.onSubmitted(name); // commit point: persist as a recent
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = widget.controller.text;
    final blank = text.trim().isEmpty;
    return HomeSectionCard(
      icon: Icons.folder_outlined,
      title: 'File Destination',
      subtitle: 'Saved inside Pictures/',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.folder_outlined, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Text('Pictures /', style: TextStyle(color: scheme.outline)),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: 'Folder name',
                    ),
                    onSubmitted: widget.onSubmitted,
                  ),
                ),
                if (text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: widget.controller.clear,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
          if (blank)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Input folder name please',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange.shade800,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in widget.recentFolders)
                ActionChip(
                  label: Text(f),
                  avatar: f == text.trim()
                      ? Icon(Icons.check, size: 16, color: scheme.primary)
                      : null,
                  backgroundColor:
                      f == text.trim() ? scheme.primaryContainer : null,
                  side: BorderSide(color: scheme.outlineVariant),
                  onPressed: () => _pickRecent(f),
                ),
            ],
          ),
        ],
      ),
    );
  }
}