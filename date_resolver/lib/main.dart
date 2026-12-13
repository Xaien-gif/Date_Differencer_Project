import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const MethodChannel _channel = MethodChannel(
    'com.example.date_resolver/bridge',
  );

  List<Map<String, dynamic>> _items = const [];
  String _status = 'Share 1 or more images to Date Resolver to test Zone 2A.';

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler(_handleNativeCall);
    _loadPendingItems();
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onSharedMediaReady') {
      await _loadPendingItems();
    }
  }

  Future<void> _loadPendingItems() async {
    try {
      final raw = await _channel.invokeListMethod<dynamic>(
        'getPendingSharedItems',
      );
      if (!mounted) return;
      final parsed = (raw ?? const [])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      setState(() {
        if (parsed.isNotEmpty) {
          _items = parsed;
          _status = 'Resolved ${parsed.length} shared item(s) via Zone 2A.';
        } else if (_items.isEmpty) {
          _status = 'Waiting for shared images (0 pending).';
        }
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() => _status = 'Bridge unavailable in non-Android test mode.');
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Bridge error: ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Date Resolver — Zone 2A Hook')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_status, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadPendingItems,
                child: const Text('Refresh Shared Items'),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return ListTile(
                      title: Text(
                        '#${item['incomingOrder']} — ${item['originalName']}',
                      ),
                      subtitle: Text(
                        'dateModifiedSec: ${item['dateModifiedSec']} | '
                        'id: ${item['mediaStoreId'] ?? 'none'} | '
                        'format: ${item['realFormatHint'] ?? '?'} | '
                        'animated: ${item['isAnimated']}',
                      ),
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