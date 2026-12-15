import 'package:material_ui/material_ui.dart';

import 'display_limits.dart';

/// Single top hint row on Dry Run (owner redesign 2026-12-15):
/// "Showing X of Y files · Tap any card for raw fields" — replaces the
/// per-card footer hint. Extracted (V2.4) so `dry_run_screen.dart`
/// stays under the 170-line cap.
Widget previewHintRow(BuildContext context, int total, int? limit) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(
          Icons.touch_app_outlined,
          size: 15,
          color: Colors.grey.shade800,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            previewHintText(total, limit),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    ),
  );
}
