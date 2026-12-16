import 'dart:async';

import 'package:flutter/services.dart';

/// V3.2 thumbnail client for the separate native thumbnail channel.
///
/// The app-wide [instance] dedupes concurrent requests for the same URI
/// and caches only successful <= 180px JPEG byte arrays (LRU, capped), so
/// scrolling a 50-file batch never re-hits the native decoder and stays
/// within a few MB. Failures are never cached: returning null lets the
/// card show its fallback icon and a later rebuild may retry. Missing
/// native side (widget tests / non-Android) also yields null. URIs are
/// never logged.
class ThumbnailClient {
  static const channelName = 'com.example.date_resolver/thumbnail';
  static const maxCachedEntries = 60;

  static final ThumbnailClient instance = ThumbnailClient();

  final MethodChannel _channel;
  final Map<String, Uint8List> _cache = {};
  final Map<String, Future<Uint8List?>> _inFlight = {};

  ThumbnailClient({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  int get cacheSize => _cache.length;

  void clearCache() {
    _cache.clear();
    _inFlight.clear();
  }

  Future<Uint8List?> load(String uriString, {required bool isVideo}) {
    if (uriString.isEmpty) return Future.value(null);
    final cached = _cache.remove(uriString);
    if (cached != null) {
      _cache[uriString] = cached; // Re-insert: most-recently-used.
      return Future.value(cached);
    }
    final pending = _inFlight[uriString];
    if (pending != null) return pending;
    final future = _fetch(uriString, isVideo: isVideo).whenComplete(() {
      _inFlight.remove(uriString);
    });
    _inFlight[uriString] = future;
    return future;
  }

  Future<Uint8List?> _fetch(String uriString, {required bool isVideo}) async {
    try {
      final raw = await _channel.invokeMethod<dynamic>('getThumbnail', {
        'uriString': uriString,
        'isVideo': isVideo,
      });
      final bytes = switch (raw) {
        Uint8List b => b,
        List<int> b => Uint8List.fromList(b),
        _ => null,
      };
      if (bytes == null || bytes.isEmpty) return null;
      _store(uriString, bytes);
      return bytes;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  void _store(String uriString, Uint8List bytes) {
    _cache.remove(uriString);
    _cache[uriString] = bytes;
    while (_cache.length > maxCachedEntries) {
      _cache.remove(_cache.keys.first);
    }
  }
}
