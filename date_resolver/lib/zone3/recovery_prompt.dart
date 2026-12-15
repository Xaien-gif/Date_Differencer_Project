import 'package:material_ui/material_ui.dart';

/// Interrupted-batch notice shown on startup (V2.4 Option 2).
///
/// Android expires the temporary gallery read permissions
/// (FLAG_GRANT_READ_URI_PERMISSION) when the app process dies, so a
/// saved batch's URIs can no longer be read — offering "Resume"
/// would only fail per-item with ERR_PERMISSION_DENIED. The honest
/// path is to say so plainly and ask the user to re-share from
/// Gallery. The caller clears the stale saved batch when this
/// dialog closes, whatever way it was dismissed.
Future<void> showInterruptedNotice(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Interrupted Batch Detected'),
      content: const Text(
        'Date Resolver was closed while processing a batch. '
        'Because Android automatically expires temporary gallery '
        'permissions when an app is closed, these files can no '
        'longer be read directly. Please re-share them from Gallery.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Clear & Dismiss'),
        ),
      ],
    ),
  );
}
