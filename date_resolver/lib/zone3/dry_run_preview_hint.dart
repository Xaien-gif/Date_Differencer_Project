// lib/zone3/dry_run_preview_hint.dart
import 'package:material_ui/material_ui.dart';

import 'display_limits.dart';

/// Single top hint row on Dry Run:
/// "Showing X of Y files · Tap any card for raw fields".
Widget previewHintRow(
  BuildContext context,
  int total,
  int? limit, {
  EdgeInsetsGeometry padding = const EdgeInsets.only(bottom: 8),
}) {
  return Padding(
    padding: padding,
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