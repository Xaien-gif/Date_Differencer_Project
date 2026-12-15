import 'package:material_ui/material_ui.dart';

/// Small rounded pill badge used on preview cards and the inspect sheet.
class PlanPill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const PlanPill({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Logical-pixel width of [text] rendered in [style] under [context]'s
/// effective text style + scaler. Merging the ambient style matters: a
/// bare [style] has no fontFamily, so tests would measure in Ahem instead
/// of the app font. Used for the pill slot, shared timestamp column, and
/// the Output file cap (owner 2026-12-15).
double measureTextWidth(BuildContext context, String text, TextStyle style) {
  final effective = DefaultTextStyle.of(context).style.merge(style);
  final painter = TextPainter(
    text: TextSpan(text: text, style: effective),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  return painter.width;
}

/// Strict two-column detail row (owner spec 2026-12-14): the label column is
/// a fixed 130dp wide and every value is left-aligned in the same column, so
/// all values start on one vertical line down the card/sheet. Values never
/// wrap by default (single line, ellipsis); filenames in the inspect sheet
/// may pass [valueMaxLines] > 1 to show the full name.
class PlanRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final String? pillText;
  final int valueMaxLines;

  const PlanRow(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.pillText,
    this.valueMaxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: 12,
      color: Colors.grey.shade700,
      fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
    );
    final valueStyle = TextStyle(
      fontSize: 12,
      fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: labelStyle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            // Pill sits INLINE beside the value (owner 2026-12-15); the
            // Wrap only drops it below when value + pill cannot fit, so a
            // full timestamp is never squeezed ellipsized by the pill.
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 2,
              children: [
                Text(
                  value,
                  maxLines: valueMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: valueStyle,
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
