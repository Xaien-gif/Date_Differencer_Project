import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../zone1/media_item_model.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'display_limit_controls.dart';
import 'dry_run_screen.dart';
import 'folder_input.dart';
import 'home_plan_section.dart';
import 'plan_builder.dart';
import 'preserve_gps_toggle.dart';
import 'timeline_preset_controls.dart';

/// Home: presets, folder input, and plan preview. Zone 1 writes nothing.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _d = TimelineSettings();
  final BridgeClient _bridge = BridgeClient();
  final TextEditingController _folderController = TextEditingController(
    text: 'DateResolver',
  );
  List<ResolvedMediaItem> _items = const [];
  List<DryRunItem> _plan = const [];
  String _status = 'Share images to Date Resolver.';
  int _stepSec = _d.stepOffsetSec;
  int _pauseSec = _d.sessionPauseThresholdSec;
  int _gapSec = _d.batchGapSec;
  int _planVersion = 0;
  List<String> _recentFolders = const ['DateResolver'];
  DisplayLimits _displayLimits = const DisplayLimits();
  bool _preserveGps = false;

  @override
  void initState() {
    super.initState();
    _bridge.onSharedMediaReady.listen((_) => _loadItems());
    _loadItems();
  }

  @override
  void dispose() {
    _folderController.dispose();
    _bridge.dispose();
    super.dispose();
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
    _plan = buildPlan(_items, _settings);
    _planVersion++;
  }
  void _applySetting(void Function() change) {
    setState(() {
      change();
      if (_items.isNotEmpty) {
        _rebuildPlan();
        _status = '${_plan.length} items ready.';
      }
    });
  }

  void _addRecentFolder(String name) {
    final next = nextRecentFolders(_recentFolders, name);
    if (!identical(next, _recentFolders)) setState(() => _recentFolders = next);
  }
  TimelineSettings get _settings => TimelineSettings(
    stepOffsetSec: _stepSec,
    sessionPauseThresholdSec: _pauseSec,
    batchGapSec: _gapSec,
  );

  /// Home -> Dry Run (writes nothing). `true` return = batch exported, clear plan.
  Future<void> _reviewPlan() async {
    final trimmed = _folderController.text.trim();
    final folder = trimmed.isEmpty ? 'DateResolver' : trimmed;
    _addRecentFolder(folder);
    final exported = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DryRunScreen(
          plan: _plan,
          settings: _settings,
          resolvedItems: _items,
          targetFolderName: folder,
          bridge: _bridge,
          displayLimits: _displayLimits, preserveGps: _preserveGps,
        ),
      ),
    );
    if (exported == true && mounted) {
      setState(() {
        _items = const [];
        _plan = const [];
        _planVersion++;
        _status = 'Export finished. Share images to start again.';
      });
    }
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
                stepSec: _stepSec,
                pauseSec: _pauseSec,
                gapSec: _gapSec,
                onStep: (v) => _applySetting(() => _stepSec = v),
                onPause: (v) => _applySetting(() => _pauseSec = v),
                onGap: (v) => _applySetting(() => _gapSec = v),
              ),
              PreserveGpsToggle(
                value: _preserveGps,
                onChanged: (v) => setState(() => _preserveGps = v)),
              const SizedBox(height: 8),
              FolderInput(
                controller: _folderController,
                recentFolders: _recentFolders,
                onSubmitted: _addRecentFolder,
              ),
              const SizedBox(height: 8),
              DisplayLimitControls(
                limits: _displayLimits,
                onChanged: (l) => setState(() => _displayLimits = l),
              ),
              const SizedBox(height: 8),
              HomePlanSection(
                hasPlan: _plan.isNotEmpty,
                onReview: _reviewPlan,
                plan: _plan,
                settings: _settings,
                resolvedItems: _items,
                version: _planVersion,
                displayLimits: _displayLimits,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
