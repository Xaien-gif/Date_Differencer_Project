import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'folder_picker_client.dart';

/// V3.3 Home button: opens the system folder picker via
/// [FolderPickerClient] and reports the outcome. Busy-guarded so a
/// double-tap cannot stack a second picker. This widget never touches
/// Home state: the owner passes [onResult] (Home replaces the batch
/// only for a non-cancelled, non-empty result — Q3 empty safety) and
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
  bool _busy = false;

  Future<void> _pick() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await _client.pickFolder();
      if (!mounted) return;
      widget.onResult(result);
    } on PlatformException catch (e) {
      if (!mounted) return;
      widget.onErrorStatus('Folder import failed: ${e.code}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _busy ? null : _pick,
      child: Text(_busy ? 'Scanning folder…' : 'Select Folder to Process'),
    );
  }
}
