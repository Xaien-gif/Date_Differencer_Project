// lib/zone3/home_section_card.dart
import 'package:material_ui/material_ui.dart';

/// V4.1 shared Home primitives (Zone 3, presentation only): every
/// section card, icon badge, value pill, and outlined pill uses the
/// same thin-outline Material 3 language (Visual Boundary Rule).

/// Outlined section card: 1dp outlineVariant border (elevation 0)
/// + soft-purple icon-badge header + body child.
class HomeSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;
  const HomeSectionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.child,
  });
  static ShapeBorder outlinedShape(BuildContext context) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      );
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: outlinedShape(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HomeIconBadge(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Soft-purple rounded badge holding a section icon.
class HomeIconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  const HomeIconBadge({super.key, required this.icon, this.size = 40});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: scheme.primary, size: size * 0.55),
    );
  }
}

/// Solid purple live-value pill (e.g. `2s`, `65 · Balanced Quality`).
/// Pass [color] for the low-quality orange warning tier.
class ValueBadge extends StatelessWidget {
  final String text;
  final Color? color;
  const ValueBadge({super.key, required this.text, this.color});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? scheme.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: scheme.onPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Stadium pill button with a crisp ~1dp outline in both states.
/// [solidSelected]: true uses solid purple fill + white text without checkmark.
class OutlinedPill extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool selected;
  final IconData? icon;
  final bool solidSelected;
  final bool showCheckmark;

  const OutlinedPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.icon,
    this.solidSelected = false,
    this.showCheckmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSolid = selected && solidSelected;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
        backgroundColor: isSolid
            ? scheme.primary
            : (selected ? scheme.primaryContainer : null),
        foregroundColor: isSolid ? scheme.onPrimary : scheme.primary,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final text = Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected && showCheckmark) ...[
                Icon(Icons.check, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
              ],
              if (icon != null) ...[
                Icon(icon, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
              ],
              if (constraints.hasBoundedWidth)
                Flexible(child: text)
              else
                text,
            ],
          );
        },
      ),
    );
  }
}