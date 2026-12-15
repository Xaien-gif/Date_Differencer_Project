import 'package:material_ui/material_ui.dart';

import 'plan_detail_row.dart';

/// Bottom grid: left = Date modified / Output file, right = Source
/// MediaStore ID / Share order at the right edge. Full mode caps the
/// left column at the Date modified width (owner 2026-12-15) so Output
/// file wraps aligned with its `AM` end, clear of the right column.
class PlanCardGrid extends StatelessWidget {
  final String dateModified, outputFile, mediaStoreId, shareOrder;

  /// Full mode: Output file shows the complete name, wrapping multi-line.
  final bool outputFileWraps;

  const PlanCardGrid({
    super.key,
    required this.dateModified,
    required this.outputFile,
    required this.mediaStoreId,
    required this.shareOrder,
    this.outputFileWraps = false,
  });

  @override
  Widget build(BuildContext context) {
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GridCell(label: 'Date modified', value: dateModified),
        const SizedBox(height: 10),
        _GridCell(
          label: 'Output file',
          value: outputFile,
          wrapValue: outputFileWraps,
        ),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GridCell(label: 'Source MediaStore ID', value: mediaStoreId),
        const SizedBox(height: 10),
        _GridCell(label: 'Share order', value: shareOrder),
      ],
    );
    if (!outputFileWraps) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          right,
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        const valueStyle = TextStyle(fontSize: 12.5);
        const labelStyle = TextStyle(fontSize: 11.5);
        var cap = measureTextWidth(context, dateModified, valueStyle) + 2;
        final rightW = [
          measureTextWidth(context, 'Source MediaStore ID', labelStyle),
          measureTextWidth(context, mediaStoreId, valueStyle),
        ].reduce((a, b) => a > b ? a : b);
        final room = c.maxWidth - rightW - 12;
        if (cap > room) cap = room < 0 ? 0 : room;
        if (cap < 120 && room > 120) cap = 120; // e.g. 'Unknown' date
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: cap, child: left),
            const Spacer(),
            right,
          ],
        );
      },
    );
  }
}

class _GridCell extends StatelessWidget {
  final String label, value;
  final bool wrapValue;

  const _GridCell({
    required this.label,
    required this.value,
    this.wrapValue = false,
  });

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
          maxLines: wrapValue ? null : 1,
          overflow: wrapValue ? TextOverflow.visible : TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5),
        ),
      ],
    );
  }
}
