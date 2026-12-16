import 'package:flutter/services.dart';

import 'bridge_models.dart';

/// V3.3 result of picking one local folder. [cancelled] means the
/// user backed out of the system picker (native replied null); an
/// empty [items] with [cancelled] false means the folder held no
/// supported photos/videos. [totalFound] counts supported top-level
/// files before the native 300-file cap; [isTruncated] marks the cap.
class FolderIngestResult {
  final List<ResolvedMediaItem> items;
  final int totalFound;
  final bool isTruncated;
  final bool cancelled;

  const FolderIngestResult({
    required this.items,
    required this.totalFound,
    required this.isTruncated,
    required this.cancelled,
  });

  const FolderIngestResult.cancelled()
      : items = const [],
        totalFound = 0,
        isTruncated = false,
        cancelled = true;

  bool get isEmpty => items.isEmpty;

  /// Owner status wording (button layer decides whether to replace).
  String statusMessage() {
    if (cancelled) return 'Folder selection cancelled.';
    if (items.isEmpty) {
      return 'No supported photos or videos found in that folder.';
    }
    if (isTruncated) {
      return 'Loaded ${items.length} of $totalFound photos/videos. '
          'Folder limit reached.';
    }
    return '${items.length} items ready.';
  }
}

/// Client for the separate native folder channel (V3.3), mirroring
/// `ThumbnailClient`: fixed channel name, injectable for tests,
/// missing native side reads as cancelled, [PlatformException]s
/// (picker busy / scan failed) propagate to the caller. URIs and
/// file names are never logged.
class FolderPickerClient {
  static const channelName = 'com.example.date_resolver/folder';

  final MethodChannel _channel;

  FolderPickerClient({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  /// Opens the system folder picker and resolves the picked folder's
  /// top-level photos/videos natively. Resolved items reuse the exact
  /// bridge map shape via [ResolvedMediaItem.fromMap].
  Future<FolderIngestResult> pickFolder() async {
    final Map<dynamic, dynamic>? raw;
    try {
      raw = await _channel.invokeMapMethod<dynamic, dynamic>('pickFolder');
    } on MissingPluginException {
      return const FolderIngestResult.cancelled();
    }
    if (raw == null) return const FolderIngestResult.cancelled();
    final rawItems = (raw['items'] as List?) ?? const [];
    return FolderIngestResult(
      items: rawItems
          .whereType<Map>()
          .map((e) => ResolvedMediaItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalFound: (raw['totalFound'] as num?)?.toInt() ?? rawItems.length,
      isTruncated: raw['truncated'] as bool? ?? false,
      cancelled: false,
    );
  }
}
