import 'package:material_ui/material_ui.dart';

/// V4.1 pinned bottom CTA (Zone 3, presentation only): the
/// "Review Dry Run ▶" bar lives in `Scaffold.bottomNavigationBar`,
/// outside the single Home scroll view (keyboard-safe). Disabled
/// (greyed) when there are no files or the folder name is blank —
/// Home owns that gating; this widget only renders it.
class HomeBottomBar extends StatelessWidget {
  final bool enabled;
  final VoidCallback? onPressed;

  const HomeBottomBar({
    super.key,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Review Dry Run',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 6),
              Icon(Icons.play_arrow, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
