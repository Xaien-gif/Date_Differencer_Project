import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../zone1/media_item_model.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limit_controls.dart';
import 'export_format_selector.dart';
import 'folder_import_button.dart';
import 'folder_input.dart';
import 'folder_picker_client.dart';
import 'home_plan_section.dart';
import 'home_recovery.dart';
import 'home_review.dart';
import 'plan_builder.dart';
import 'preserve_gps_toggle.dart';
import 'preserve_photo_details_toggle.dart';
import 'recovery_store.dart';
import 'timeline_preset_controls.dart';

/// Home: presets, folder input, plan preview. Zone 1 writes nothing.
/// V2.4: settings save/restore + interrupted notice in `home_recovery.dart`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BridgeClient _bridge = BridgeClient();
  final RecoveryStore _store = RecoveryStore();
  final HomeSettingsState _s = HomeSettingsState();
  final _folderController = TextEditingController(text: 'DateResolver');
  List<ResolvedMediaItem> _items = const [];
  List<DryRunItem> _plan = const [];
  String _status = 'Share images to Date Resolver.';
  int _planVersion = 0;

  @override
  void initState() {
    super.initState();
    _bridge.onSharedMediaReady.listen((_) => _loadItems());
    _initRecovery();
  }

  @override
  void dispose() {
    _folderController.dispose(); _bridge.dispose(); super.dispose();
  }

  /// Startup: restore settings, load a fresh share, then show the
  /// interrupted-batch notice if a stale batch was saved (its URIs
  /// are dead after a kill; any fresh share stays loaded on Home).
  Future<void> _initRecovery() async {
    await restoreHomeSettings(_store, (saved) {
      if (!mounted) return;
      setState(() { _s.apply(saved); _folderController.text = saved.folderName; });
    });
    await _loadItems();
    if (!mounted) return;
    await maybeShowInterruptedNotice(context, store: _store);
  }

  Future<void> _loadItems() async {
    try {
      final items = await _bridge.getPendingSharedItems();
      if (!mounted) return;
      setState(() {
        _items = items;
        if (items.isEmpty) { _plan = const []; _status = 'Waiting for shared images.'; }
        else { _rebuildPlan(); _status = '${_plan.length} items ready.'; }
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Bridge error: ${e.code}');
    }
  }

  void _rebuildPlan() {
    _plan = buildPlan(_items, _s.timeline, exportFormat: _s.exportFormat);
    _planVersion++;
  }
  // V3.3 Q3: replace batch only when non-cancelled and non-empty.
  void _onFolderResult(FolderIngestResult r) => setState(() {
        if (!r.cancelled && r.items.isNotEmpty) { _items = r.items; _rebuildPlan(); }
        _status = r.statusMessage();
      });

  void _saveSettings() => unawaited(_store.saveSettings(_s.snapshot(_folderController.text)));

  void _applySetting(void Function() change) {
    setState(() {
      change();
      if (_items.isNotEmpty) { _rebuildPlan(); _status = '${_plan.length} items ready.'; }
    });
    _saveSettings();
  }

  void _addRecentFolder(String name) {
    final next = nextRecentFolders(_s.recentFolders, name);
    if (identical(next, _s.recentFolders)) return;
    setState(() => _s.recentFolders = next); _saveSettings();
  }

  /// Home -> Dry Run (writes nothing; logic in home_review.dart).
  Future<void> _reviewPlan() => reviewPlan(context, plan: _plan, settings: _s.timeline,
      resolvedItems: _items, folderText: _folderController.text, bridge: _bridge,
      displayLimits: _s.displayLimits, preserveGps: _s.preserveGps, preservePhotoDetails: _s.preservePhotoDetails,
      exportFormat: _s.exportFormat, jpgQuality: _s.jpgQuality,
      onFolder: _addRecentFolder, onExported: _clearAfterExport,
      batchSettings: _s.snapshot(_folderController.text), recoveryStore: _store);

  void _clearAfterExport() {
    if (!mounted) return;
    setState(() { _items = const []; _plan = const []; _planVersion++; _status = 'Export finished. Share images to start again.'; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Date Resolver')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_status, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              TimelinePresetControls(
                stepSec: _s.stepSec, pauseSec: _s.pauseSec, gapSec: _s.gapSec,
                initialCustomStepSec: _s.customStepSec, initialCustomPauseSec: _s.customPauseSec,
                initialCustomGapSec: _s.customGapSec,
                onStep: (v) => _applySetting(() => _s.stepSec = v),
                onPause: (v) => _applySetting(() => _s.pauseSec = v),
                onGap: (v) => _applySetting(() => _s.gapSec = v),
                onCustomStepChanged: (v) => _s.customStepSec = v,
                onCustomPauseChanged: (v) => _s.customPauseSec = v,
                onCustomGapChanged: (v) => _s.customGapSec = v,
              ),
              PreserveGpsToggle(value: _s.preserveGps, onChanged: (v) { setState(() => _s.preserveGps = v); _saveSettings(); }),
              PreservePhotoDetailsToggle(value: _s.preservePhotoDetails, onChanged: (v) { setState(() => _s.preservePhotoDetails = v); _saveSettings(); }),
              ExportFormatSelector(
                format: _s.exportFormat, quality: _s.jpgQuality, hasJpgOriginal: batchHasJpgOriginal(_items),
                onFormatChanged: (v) => _applySetting(() => _s.exportFormat = v),
                onQualityChanged: (v) => _s.jpgQuality = v, // No setState: slider owns visuals.
                onQualityChangeEnd: (v) { _s.jpgQuality = v; _saveSettings(); },
              ),
              const SizedBox(height: 8),
              FolderInput(controller: _folderController, recentFolders: _s.recentFolders,
                  onSubmitted: _addRecentFolder, onChanged: (_) => _saveSettings()),
              const SizedBox(height: 8),
              FolderImportButton(onResult: _onFolderResult,
                  onErrorStatus: (m) => setState(() => _status = m)),
              const SizedBox(height: 8),
              DisplayLimitControls(limits: _s.displayLimits, onChanged: (l) { setState(() => _s.displayLimits = l); _saveSettings(); }),
              const SizedBox(height: 8),
              HomePlanSection(
                hasPlan: _plan.isNotEmpty, onReview: _reviewPlan, plan: _plan,
                settings: _s.timeline, resolvedItems: _items, version: _planVersion,
                displayLimits: _s.displayLimits,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
