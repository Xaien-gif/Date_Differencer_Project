import 'package:material_ui/material_ui.dart';

import 'plan_detail_row.dart';

/// Time row (owner 2026-12-15): date + pill FLUSH RIGHT, no dead gap.
/// Both rows share [timestampWidth] so dates start on one line; Original
/// reserves an invisible pill-width slot. Pill wraps only if very long.
class PlanTimeRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  final String? pillText, pillSlotText;
  final double timestampWidth;

  const PlanTimeRow(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.pillText,
    this.pillSlotText,
    required this.timestampWidth,
  });

  @override
  Widget build(BuildContext context) {
    const pillStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.w600);
    final slotW = pillSlotText == null
        ? 0.0
        : measureTextWidth(context, pillSlotText!, pillStyle) + 12;
    final tsStyle = TextStyle(
      fontSize: 13,
      fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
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
          const SizedBox(width: 2),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                // Clamp to available width (wide Ahem test font) so the
                // row ellipsizes in tests instead of overflowing.
                final tsW = timestampWidth > c.maxWidth
                    ? c.maxWidth
                    : timestampWidth;
                return Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 2,
                  runSpacing: 4,
                  children: [
                    SizedBox(
                      width: tsW,
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tsStyle,
                      ),
                    ),
                    if (pillText != null)
                      PlanPill(
                        text: pillText!,
                        bg: Colors.green.shade100,
                        fg: Colors.green.shade900,
                      ),
                    if (pillSlotText != null && slotW > 0)
                      SizedBox(width: slotW, height: 18),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
