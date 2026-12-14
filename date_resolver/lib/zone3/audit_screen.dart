import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_file_list.dart';
import 'audit_summary.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';

/// Audit: runs the approved export once and shows its verified result.
///
/// Reached only via Dry Run Approve. Subscribes to `onExportProgress`
/// BEFORE calling `bridge.exportItems()`, then shows per-file logs
/// and counts. PopScope blocks system back mid-batch;
/// Done pops with `true` when finished.
class AuditScreen extends StatefulWidget {
  final BridgeClient bridge;
  final String targetFolderName;
  final List<ExportItemRequest> items;

  const AuditScreen({
    super.key,
    required this.bridge,
    required this.targetFolderName,
    required this.items,
  });

  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  StreamSubscription<ExportProgress>? _progressSub;
  ExportResult? _result;
  String? _errorCode;
  bool _running = true;
  bool _started = false;
  ExportProgress _progress = const ExportProgress(current: 0, total: 0);

  @override
  void initState() {
    super.initState();
    _progressSub = widget.bridge.onExportProgress.listen((p) {
      if (mounted) setState(() => _progress = p);
    });
    _runExport();
  }

  @override
  void dispose() {
    _progressSub?.cancel();
    super.dispose();
  }

  Future<void> _runExport() async {
    if (_started) return;
    _started = true;
    try {
      final result = await widget.bridge.exportItems(
        targetFolderName: widget.targetFolderName,
        items: widget.items,
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _running = false;
        _progress = ExportProgress(
          current: widget.items.length,
          total: widget.items.length,
        );
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCode = e.code;
        _running = false;
        _result = ExportResult(
          succeededCount: 0,
          warningCount: 0,
          failedCount: widget.items.length,
          fileLogs: widget.items
              .map(
                (i) => ExportFileLog(
                  originalName: i.originalName,
                  targetName: i.targetName,
                  status: 'failed',
                  errorCode: e.code,
                  reason: 'Export failed',
                ),
              )
              .toList(),
        );
      });
    }
  }

  void _finish() {
    // Fire-and-forget: send the task behind Android Home now, then pop
    // true so Home clears its plan. The native call does not depend on
    // this widget staying alive, and errors are swallowed in the bridge.
    unawaited(widget.bridge.exitToHome());
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_running,
      child: Scaffold(
        appBar: AppBar(title: const Text('Export Audit')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Folder: Pictures/${widget.targetFolderName}/'),
              const SizedBox(height: 8),
              AuditSummary(
                progress: _progress,
                fallbackTotal: widget.items.length,
                running: _running,
                result: _result,
              ),
              if (_errorCode != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Bridge error: $_errorCode',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              Expanded(
                child: AuditFileList(
                  logs: _result?.fileLogs ?? const [],
                  requests: widget.items,
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _running ? null : _finish,
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
