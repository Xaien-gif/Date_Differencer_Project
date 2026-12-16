import 'package:material_ui/material_ui.dart';

/// Manual limiter-value dialog (extracted verbatim from the old
/// `display_limit_controls.dart` for V4.1 so the slider-based
/// Display Limiters card stays under the line cap). Positive whole
/// number, or null when cancelled. The dialog widget owns its
/// [TextEditingController] and disposes it in [State.dispose] —
/// disposing right after `showDialog` returns would crash the
/// TextField while the exit animation is still using it.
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
