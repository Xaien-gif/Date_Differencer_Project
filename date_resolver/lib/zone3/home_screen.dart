import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../zone1/collision_resolver.dart';
import '../zone1/media_item_model.dart';
import '../zone1/timeline_calculator.dart';
import '../zone1/timeline_sorter.dart';
import 'bridge_client.dart';
import 'bridge_models.dart';
import 'plan_list.dart';
import 'preset_selector.dart';

/// Home: waiting state, share instructions, timeline presets, folder input.
/// Runs the Zone 1 pipeline (no writes) to prove settings + folder flow.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _d = TimelineSettings();
  final BridgeClient _bridge = BridgeClient();
  final TextEditingController _folderController = TextEditingController(text: 'DateResolver');
  List<ResolvedMediaItem> _items = const [];
  List<DryRunItem> _plan = const [];
  String _status = 'Share images to Date Resolver.';
  int _stepSec = _d.stepOffsetSec;
  int _pauseSec = _d.sessionPauseThresholdSec;
  int _gapSec = _d.batchGapSec;
  int _planVersion = 0;
  List<String> _recentFolders = const ['DateResolver'];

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
        if (items.isEmpty) {
          _plan = const [];
          _status = 'Waiting for shared images.';
        } else {
          _rebuildPlan();
          _status = '${_plan.length} items ready.';
        }
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Bridge error: ${e.code}');
    }
  }

  void _rebuildPlan() {
    final inputs = _items
        .map((item) => MediaItemInput(
              incomingOrder: item.incomingOrder,
              uriString: item.uriString,
              originalName: item.originalName,
              dateModifiedSec: item.dateModifiedSec,
              mediaStoreId: item.mediaStoreId,
              realFormatHint: item.realFormatHint,
              isAnimated: item.isAnimated,
            ))
        .toList();
    final settings = TimelineSettings(stepOffsetSec: _stepSec, sessionPauseThresholdSec: _pauseSec, batchGapSec: _gapSec);
    _plan = CollisionResolver.resolve(
      TimelineCalculator.calculate(TimelineSorter.sort(inputs), settings: settings),
    );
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
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _recentFolders = [trimmed, ..._recentFolders.where((f) => f != trimmed)]
          .take(5)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Date Resolver')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_status, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            PresetSelector(
              label: 'Step',
              presets: TimelineSettings.stepOffsetPresetsSec,
              selected: _stepSec,
              formatter: (s) => '${s}s',
              onSelected: (v) => _applySetting(() => _stepSec = v),
            ),
            PresetSelector(
              label: 'Pause',
              presets: TimelineSettings.sessionPausePresetsSec,
              selected: _pauseSec,
              formatter: (s) => '${s}s',
              onSelected: (v) => _applySetting(() => _pauseSec = v),
            ),
            PresetSelector(
              label: 'Gap',
              presets: TimelineSettings.batchGapPresetsSec,
              selected: _gapSec,
              formatter: (s) =>
                  s == 0 ? 'Off' : (s % 60 == 0 ? '${s ~/ 60}m' : '${s}s'),
              onSelected: (v) => _applySetting(() => _gapSec = v),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _folderController,
              decoration: const InputDecoration(labelText: 'Export folder (in Pictures/)'),
              onSubmitted: _addRecentFolder,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _recentFolders
                  .map((f) => ActionChip(
                        label: Text(f),
                        onPressed: () => _folderController.text = f,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: PlanListView(plan: _plan, key: ValueKey(_planVersion)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
