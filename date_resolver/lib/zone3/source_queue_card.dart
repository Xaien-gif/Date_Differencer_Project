import 'package:material_ui/material_ui.dart';

import 'home_section_card.dart';

/// V4.1 top "Source Queue" card (Zone 3, presentation only): cleanly
/// separates Input (top) from Output (bottom) on Home. Empty state
/// waits for shared media; active state shows the loaded count. The
/// Add Folder / Add Files buttons are passed as [buttons] so the
/// single busy-guarded import widget stays the only button owner.
/// A small status line appears only for non-default states (cancel,
/// empty folder, errors) — clean idle hides it.
class SourceQueueCard extends StatelessWidget {
  final int fileCount;
  final String status;
  final bool showStatus;
  final Widget buttons;

  const SourceQueueCard({
    super.key,
    required this.fileCount,
    required this.status,
    required this.showStatus,
    required this.buttons,
  });

  @override
  Widget build(BuildContext context) {
    final empty = fileCount <= 0;
    return HomeSectionCard(
      icon: empty ? Icons.file_download_outlined : Icons.photo_library_outlined,
      title: empty
          ? 'Waiting for shared images'
          : fileCount == 1
              ? '1 file selected'
              : '$fileCount files selected',
      subtitle: empty
          ? 'Share from gallery, or add below'
          : 'Ready to resolve dates',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buttons,
          if (showStatus && status.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              status,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
