import 'package:material_ui/material_ui.dart';

import 'plan_detail_row.dart';

/// Time-comparison row on a preview card (owner redesign 2026-12-15):
/// label on the left, value right-aligned on the right. The optional
/// adjustment pill (e.g. `+6s`) sits beside the value and **wraps below
/// it** when the line is too tight at 360dp, so a long timestamp is never
/// ellipsized by the pill.
class PlanTimeRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final String? pillText;

  const PlanTimeRow(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.pillText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
                if (pillText != null)
                  PlanPill(
                    text: pillText!,
                    bg: Colors.green.shade100,
                    fg: Colors.green.shade900,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-column metadata grid at the bottom of a preview card (owner
/// redesign 2026-12-15): left column = Date modified / Output file,
/// right column = Source MediaStore ID / Share order. Each value sits
/// under its small grey label so cards stay short and scannable.
class PlanCardGrid extends StatelessWidget {
  final String dateModified;
  final String outputFile;
  final String mediaStoreId;
  final String shareOrder;

  const PlanCardGrid({
    super.key,
    required this.dateModified,
    required this.outputFile,
    required this.mediaStoreId,
    required this.shareOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GridCell(label: 'Date modified', value: dateModified),
              const SizedBox(height: 10),
              _GridCell(label: 'Output file', value: outputFile),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GridCell(label: 'Source MediaStore ID', value: mediaStoreId),
              const SizedBox(height: 10),
              _GridCell(label: 'Share order', value: shareOrder),
            ],
          ),
        ),
      ],
    );
  }
}

class _GridCell extends StatelessWidget {
  final String label;
  final String value;

  const _GridCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5),
        ),
      ],
    );
  }
}
