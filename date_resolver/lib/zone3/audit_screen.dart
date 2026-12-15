import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'audit_action_bar.dart';
import 'audit_error_result.dart';
import 'audit_file_list.dart';
import 'audit_summary.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limits.dart';

/// Audit: runs the approved export once and shows its verified result.
///
/// Reached only via Dry Run Approve. Subscribes to `onExportProgress`
/// BEFORE calling `bridge.exportItems()`, then shows the summary card
/// and compact per-file result cards. PopScope blocks system back
/// mid-batch. Open Gallery launches the default gallery app; Done
/// stays in-app and pops `true` (Dry Run then pops to Home root).
class AuditScreen extends StatefulWidget {
  final BridgeClient bridge;
  final String targetFolderName;
  final List<ExportItemRequest> items;

  /// Dry Run plan, parallel to [items], for original-date/shift display.
  final List<DryRunItem> plan;

  /// Home/Dry Run limits; Audit uses `filenameLimit` only (file list doc).
  final DisplayLimits displayLimits;

  /// V2.4 batch tracking: absolute count = [progressOffset] + this
  /// batch's progress; [onFinished] fires once with the final result
  /// (success or synthesized failure) to clear the saved batch.
  final int progressOffset;
  final ValueChanged<int>? onProgress;
  final VoidCallback? onFinished;
  const AuditScreen({
    super.key,
    required this.bridge,
    required this.targetFolderName,
    required this.items,
    this.plan = const [],
    this.displayLimits = const DisplayLimits(),
    this.progressOffset = 0,
    this.onProgress,
    this.onFinished,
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
      widget.onProgress?.call(widget.progressOffset + p.current);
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
      // Batch finished cleanly: clear the saved interrupted batch now
      // (even if the app is killed while this screen sits here).
      widget.onFinished?.call();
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
      widget.onFinished?.call();
      setState(() {
        _errorCode = e.code;
        _running = false;
        _result = failedExportResult(widget.items, e.code);
      });
    }
  }

  void _openGallery() {
    // Fire-and-forget: native side launches the default gallery/photos
    // app generally (no subfolder deep-link); errors are swallowed there.
    unawaited(widget.bridge.openGallery());
  }

  void _finish() {
    // Done stays inside Date Resolver (owner redesign 2026-12-15):
    // pop true to Dry Run, which pops true to Home root and clears
    // the finished batch. No exit-to-phone-Home, no Gallery launch.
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
              AuditSummary(
                progress: _progress,
                fallbackTotal: widget.items.length,
                running: _running,
                result: _result,
                targetFolderName: widget.targetFolderName,
              ),
              const SizedBox(height: 12),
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
                  plan: widget.plan,
                  displayLimits: widget.displayLimits,
                ),
              ),
              const SizedBox(height: 12),
              AuditActionBar(
                running: _running,
                onOpenGallery: _openGallery,
                onDone: _finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
