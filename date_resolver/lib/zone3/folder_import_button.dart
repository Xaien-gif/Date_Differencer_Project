import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'folder_picker_client.dart';
import 'home_section_card.dart';

/// V3.3/V3.4 Home import buttons (V4.1 restyle): "Add Folder"
/// (system folder picker) and "Add Files" (system multi-file
/// picker) as side-by-side outlined pills via [FolderPickerClient].
/// One shared busy guard disables both while either picker/scan
/// runs, so a double-tap cannot stack a second picker. This widget
/// never touches Home state: the owner passes [onResult] (Home
/// replaces the batch only for a non-cancelled, non-empty result)
/// and [onErrorStatus] for picker/scan failures, which also keep
/// any existing batch intact. SAF logic itself is frozen.
class FolderImportButton extends StatefulWidget {
  final FolderPickerClient? client;
  final void Function(FolderIngestResult result) onResult;
  final void Function(String message) onErrorStatus;

  const FolderImportButton({
    super.key,
    this.client,
    required this.onResult,
    required this.onErrorStatus,
  });

  @override
  State<FolderImportButton> createState() => _FolderImportButtonState();
}

class _FolderImportButtonState extends State<FolderImportButton> {
  late final FolderPickerClient _client =
      widget.client ?? FolderPickerClient();

  /// Which scan is running: 'folder', 'files', or null when idle.
  String? _scanning;
  bool get _busy => _scanning != null;

  Future<void> _pick(
    String kind,
    Future<FolderIngestResult> Function() run,
  ) async {
    if (_busy) return;
    setState(() => _scanning = kind);
    try {
      final result = await run();
      if (!mounted) return;
      widget.onResult(result);
    } on PlatformException catch (e) {
      if (!mounted) return;
      widget.onErrorStatus('Folder import failed: ${e.code}');
    } finally {
      if (mounted) setState(() => _scanning = null);
    }
  }

  Widget _button(String kind, IconData icon, String idle, String busyText,
      Future<FolderIngestResult> Function() run) {
    return OutlinedPill(
      icon: icon,
      label: _scanning == kind ? busyText : idle,
      onPressed: _busy ? null : () => _pick(kind, run),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _button(
            'folder',
            Icons.folder_outlined,
            'Add Folder',
            'Scanning folder…',
            _client.pickFolder,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _button(
            'files',
            Icons.image_outlined,
            'Add Files',
            'Scanning files…',
            _client.pickFiles,
          ),
        ),
      ],
    );
  }
}
