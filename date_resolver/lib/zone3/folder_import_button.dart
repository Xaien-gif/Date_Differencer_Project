import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'folder_picker_client.dart';

/// V3.3/V3.4 Home import buttons: "Select Folder" (system folder
/// picker) and "Select Files" (system multi-file picker) side by
/// side via [FolderPickerClient]. One shared busy guard disables
/// both while either picker/scan runs, so a double-tap cannot stack
/// a second picker. This widget never touches Home state: the owner
/// passes [onResult] (Home replaces the batch only for a
/// non-cancelled, non-empty result — Q3 empty safety) and
/// [onErrorStatus] for picker/scan failures, which also keep any
/// existing batch intact.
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

  Widget _button(String kind, String idle, String busyText,
      Future<FolderIngestResult> Function() run) {
    return ElevatedButton(
      onPressed: _busy ? null : () => _pick(kind, run),
      child: Text(_scanning == kind ? busyText : idle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _button(
            'folder',
            'Select Folder',
            'Scanning folder…',
            _client.pickFolder,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _button(
            'files',
            'Select Files',
            'Scanning files…',
            _client.pickFiles,
          ),
        ),
      ],
    );
  }
}
