import 'package:material_ui/material_ui.dart';

/// Manual timing value dialog (V2.2), styled like the Display Limiters
/// Custom dialog in display_limit_controls.dart. The dialog widget owns
/// and disposes its [TextEditingController]. Returns the typed value in
/// the caller's unit (seconds or minutes), or null when cancelled.
Future<int?> askCustomTiming(
  BuildContext context, {
  required String title,
  required String unitLabel,
  required String hintText,
  int? initial,
}) => showDialog<int>(
  context: context,
  builder: (_) => _CustomTimingDialog(
    title: title,
    unitLabel: unitLabel,
    hintText: hintText,
    initial: initial,
  ),
);

class _CustomTimingDialog extends StatefulWidget {
  final String title;
  final String unitLabel;
  final String hintText;
  final int? initial;

  const _CustomTimingDialog({
    required this.title,
    required this.unitLabel,
    required this.hintText,
    this.initial,
  });

  @override
  State<_CustomTimingDialog> createState() => _CustomTimingDialogState();
}

class _CustomTimingDialogState extends State<_CustomTimingDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initial == null ? '' : '${widget.initial}',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value <= 0) {
      setState(() => _error = 'Enter a number above 0');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const ValueKey('custom-timing-field'),
      controller: _controller,
      keyboardType: TextInputType.number,
      autofocus: true,
      decoration: InputDecoration(
        labelText: widget.unitLabel,
        hintText: widget.hintText,
        errorText: _error,
      ),
      onSubmitted: (_) => _apply(),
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
