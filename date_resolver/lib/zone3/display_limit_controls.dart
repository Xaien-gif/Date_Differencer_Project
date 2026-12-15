import 'package:material_ui/material_ui.dart';

import 'display_limits.dart';
import 'limiter_row.dart';

/// Phase C limiter selectors on Home (owner 2026-12-15): clean Material 3
/// card with icon headers and choice chips. Display-only — changing these
/// never rebuilds the plan and never affects processing or export.
class DisplayLimitControls extends StatelessWidget {
  final DisplayLimits limits;
  final ValueChanged<DisplayLimits> onChanged;

  const DisplayLimitControls({
    super.key,
    required this.limits,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.tune,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Display limiters',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const Chip(
                  label: Text('Display only'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 16),
            LimiterRow(
              title: 'Filename shown',
              icon: Icons.text_fields,
              helper:
                  'Shortens names on preview cards only. '
                  'Export names never change.',
              presets: filenameLimitPresets,
              selected: limits.filenameLimit,
              custom: limits.customFilenameLimit,
              keyPrefix: 'name-limit',
              onPreset: (v) => onChanged(limits.selectFilename(v)),
              onCustomTap: () async {
                final v = await askCustomLimit(
                  context,
                  'Filename length',
                  limits.customFilenameLimit,
                );
                if (v != null) onChanged(limits.selectCustomFilename(v));
              },
            ),
            const SizedBox(height: 16),
            LimiterRow(
              title: 'Preview files',
              icon: Icons.photo_library_outlined,
              helper:
                  'Limits cards on screen only. '
                  'Export always includes every file.',
              presets: previewLimitPresets,
              selected: limits.previewLimit,
              custom: limits.customPreviewLimit,
              keyPrefix: 'preview-limit',
              onPreset: (v) => onChanged(limits.selectPreview(v)),
              onCustomTap: () async {
                final v = await askCustomLimit(
                  context,
                  'Preview file count',
                  limits.customPreviewLimit,
                );
                if (v != null) onChanged(limits.selectCustomPreview(v));
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Manual value dialog: positive whole number, or null when cancelled.
/// The dialog widget owns its [TextEditingController] and disposes it in
/// [State.dispose] — disposing right after `showDialog` returns would crash
/// the TextField while the exit animation is still using it.
Future<int?> askCustomLimit(
  BuildContext context,
  String title,
  int? initial,
) => showDialog<int>(
  context: context,
  builder: (_) => _CustomLimitDialog(title: title, initial: initial),
);

class _CustomLimitDialog extends StatefulWidget {
  final String title;
  final int? initial;
  const _CustomLimitDialog({required this.title, this.initial});
  @override
  State<_CustomLimitDialog> createState() => _CustomLimitDialogState();
}

class _CustomLimitDialogState extends State<_CustomLimitDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial?.toString() ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value <= 0) {
      setState(() => _error = 'Enter a number above 0');
    } else {
      Navigator.of(context).pop(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('custom-limit-field'),
        controller: _controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'Maximum',
          hintText: 'e.g. 30',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _apply, child: const Text('Apply')),
      ],
    );
  }
}
