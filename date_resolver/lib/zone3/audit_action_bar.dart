import 'package:material_ui/material_ui.dart';

/// Bottom Export Audit action bar (owner redesign 2026-12-15).
///
/// Left outlined pill opens the phone's default gallery/photos app
/// generally. Right filled pill is Done and stays inside Date Resolver.
/// Both are disabled while the export is still running.
class AuditActionBar extends StatelessWidget {
  final bool running;
  final VoidCallback? onOpenGallery;
  final VoidCallback? onDone;

  const AuditActionBar({
    super.key,
    required this.running,
    required this.onOpenGallery,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: running ? null : onOpenGallery,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Open Gallery'),
            style: _pillStyle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: running ? null : onDone,
            style: _pillStyle,
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }

  static final ButtonStyle _pillStyle = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  );
}
