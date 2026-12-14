import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'zone1/collision_resolver.dart';
import 'zone1/media_item_model.dart';
import 'zone1/timeline_calculator.dart';
import 'zone1/timeline_sorter.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const MethodChannel _channel = MethodChannel('com.example.date_resolver/bridge');
  List<Map<String, dynamic>> _items = const [];
  String _status = 'Share images to Date Resolver to test Zone 2B Export.';
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler(_handleNativeCall);
    _loadPendingItems();
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onSharedMediaReady') {
      await _loadPendingItems();
    } else if (call.method == 'onExportProgress') {
      final args = Map<String, dynamic>.from(call.arguments as Map);
      setState(() => _status = 'Exporting: ${args['current']} of ${args['total']}...');
    }
  }

  Future<void> _loadPendingItems() async {
    try {
      final raw = await _channel.invokeListMethod<dynamic>('getPendingSharedItems');
      if (!mounted) return;
      final parsed = (raw ?? const [])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      setState(() {
        if (parsed.isNotEmpty) {
          _items = parsed;
          _status = 'Resolved ${parsed.length} item(s). Ready to Export!';
        } else if (_items.isEmpty) {
          _status = 'Waiting for shared images (0 pending).';
        }
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() => _status = 'Bridge unavailable in non-Android mode.');
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Bridge error: ${e.code}');
    }
  }

  Future<void> _runExport() async {
    if (_items.isEmpty || _isExporting) return;
    setState(() {
      _isExporting = true;
      _status = 'Preparing export plan using Zone 1...';
    });

    try {
      final inputs = _items.map((m) => MediaItemInput(
        incomingOrder: m['incomingOrder'] as int,
        uriString: m['uriString'] as String,
        originalName: m['originalName'] as String,
        dateModifiedSec: (m['dateModifiedSec'] as num).toInt(),
        mediaStoreId: m['mediaStoreId'] as int?,
        realFormatHint: m['realFormatHint'] as String?,
        isAnimated: (m['isAnimated'] as bool?) ?? false,
      )).toList();

      final planned = CollisionResolver.resolve(
        TimelineCalculator.calculate(TimelineSorter.sort(inputs)),
      );

      final payload = {
        'targetFolderName': 'DateResolverTest',
        'items': planned.map((p) => {
          'uriString': p.uriString,
          'originalName': p.originalName,
          'targetName': p.targetName,
          'assignedTimeSec': p.assignedTimeSec,
        }).toList(),
      };

      final rawResult = await _channel.invokeMapMethod<dynamic, dynamic>('exportItems', payload);
      final result = Map<String, dynamic>.from(rawResult ?? {});
      final succeeded = result['succeededCount'] ?? 0;
      final failed = result['failedCount'] ?? 0;
      final logs = (result['fileLogs'] as List?)?.cast<Map>() ?? [];
      final firstFail = logs.firstWhere((l) => l['status'] == 'failed', orElse: () => {});
      final failReason = firstFail['reason'] ?? firstFail['errorCode'] ?? '';

      setState(() {
        if (failed == 0) {
          _status = 'Export Done! Succeeded: $succeeded, Failed: 0.\n'
              'Check Pictures/DateResolverTest on your phone!';
        } else {
          _status = 'Succeeded: $succeeded, Failed: $failed.\nReason: $failReason';
        }
      });
    } catch (e) {
      setState(() => _status = 'Export failed: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Date Resolver — Zone 2B Test')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_status, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(onPressed: _loadPendingItems, child: const Text('Refresh')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _items.isNotEmpty && !_isExporting ? _runExport : null,
                      child: Text(_isExporting ? 'Exporting...' : 'Export to Pictures'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return ListTile(
                      title: Text('#${item['incomingOrder']} — ${item['originalName']}'),
                      subtitle: Text('format: ${item['realFormatHint'] ?? '?'} | dateSec: ${item['dateModifiedSec']}'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}