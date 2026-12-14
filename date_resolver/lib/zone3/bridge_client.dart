import 'dart:async';
import 'package:flutter/services.dart';
import 'bridge_models.dart';

/// Clean MethodChannel messenger for the Zone 2 <-> Zone 3 bridge.
///
/// Exposes native callbacks as streams ([onSharedMediaReady],
/// [onExportProgress]). Never logs full private paths/URIs.
class BridgeClient {
  static const channelName = 'com.example.date_resolver/bridge';

  final MethodChannel _channel;
  final StreamController<int> _readyController = StreamController<int>.broadcast();
  final StreamController<ExportProgress> _progressController =
      StreamController<ExportProgress>.broadcast();

  Stream<int> get onSharedMediaReady => _readyController.stream;
  Stream<ExportProgress> get onExportProgress => _progressController.stream;

  BridgeClient({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName) {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onSharedMediaReady':
        final count = (call.arguments as Map?)?['count'] as int? ?? 0;
        if (!_readyController.isClosed) _readyController.add(count);
        break;
      case 'onExportProgress':
        final args = call.arguments as Map?;
        if (!_progressController.isClosed) {
          _progressController.add(ExportProgress(
            current: (args?['current'] as num?)?.toInt() ?? 0,
            total: (args?['total'] as num?)?.toInt() ?? 0,
          ));
        }
        break;
    }
  }

  Future<String> ping() async {
    try {
      return (await _channel.invokeMethod<String>('ping')) ?? 'ok';
    } on MissingPluginException {
      return 'unavailable';
    } on PlatformException catch (e) {
      return 'error:${e.code}';
    }
  }

  Future<bool> hasPendingSharedItems() async {
    try {
      return (await _channel.invokeMethod<bool>('hasPendingSharedItems')) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Returns resolved shared items. May throw [PlatformException] with a
  /// fixed code (e.g. `ERR_RESOLVE_FAILED`); no URI details are logged here.
  Future<List<ResolvedMediaItem>> getPendingSharedItems() async {
    try {
      final raw = await _channel.invokeListMethod<dynamic>('getPendingSharedItems');
      return (raw ?? const [])
          .whereType<Map>()
          .map((e) => ResolvedMediaItem.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<ExportResult> exportItems({
    required String targetFolderName,
    required List<ExportItemRequest> items,
  }) async {
    try {
      final payload = {
        'targetFolderName': targetFolderName,
        'items': items.map((e) => e.toMap()).toList(),
      };
      final raw = await _channel.invokeMapMethod<dynamic, dynamic>('exportItems', payload);
      return ExportResult.fromMap(Map<String, dynamic>.from(raw ?? {}));
    } on MissingPluginException {
      return const ExportResult(
        succeededCount: 0,
        warningCount: 0,
        failedCount: 0,
        fileLogs: [],
      );
    }
  }

  /// Sends this app's task to the background (Android Home). Fire-and-forget:
  /// no handler in widget tests / non-Android is fine.
  Future<void> exitToHome() async {
    try {
      await _channel.invokeMethod<void>('exitToHome');
    } on MissingPluginException {
      // No native side (tests / desktop): nothing to do.
    } on PlatformException {
      // Exit is best-effort; never surface an error for it.
    }
  }

  /// Launches the phone's default gallery/photos app generally
  /// (no subfolder deep-link). Fire-and-forget best-effort, like
  /// [exitToHome]: tests / non-Android / no gallery app are fine.
  Future<void> openGallery() async {
    try {
      await _channel.invokeMethod<void>('openGallery');
    } on MissingPluginException {
      // No native side (tests / desktop): nothing to do.
    } on PlatformException {
      // Opening the gallery is best-effort; never surface an error.
    }
  }

  void dispose() {
    _readyController.close();
    _progressController.close();
  }
}
