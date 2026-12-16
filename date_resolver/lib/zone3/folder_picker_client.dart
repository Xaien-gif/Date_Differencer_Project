import 'package:flutter/services.dart';

import 'bridge_models.dart';

/// V3.3/V3.4 ingest result. [cancelled] means the user backed out of
/// the system picker (native replied null); an empty [items] with
/// [cancelled] false means nothing supported was found. [totalFound]
/// counts supported files before the native 300-file cap;
/// [isTruncated] marks the cap. [fromFolder] selects folder (V3.3)
/// vs files (V3.4) status wording; it never affects replacement —
/// Home replaces the batch only when non-cancelled and non-empty.
class FolderIngestResult {
  final List<ResolvedMediaItem> items;
  final int totalFound;
  final bool isTruncated;
  final bool cancelled;
  final bool fromFolder;

  const FolderIngestResult({
    required this.items,
    required this.totalFound,
    required this.isTruncated,
    required this.cancelled,
    this.fromFolder = true,
  });

  const FolderIngestResult.cancelled({this.fromFolder = true})
    : items = const [],
      totalFound = 0,
      isTruncated = false,
      cancelled = true;

  bool get isEmpty => items.isEmpty;

  /// Owner status wording (button layer decides whether to replace).
  String statusMessage() {
    if (cancelled) {
      return fromFolder
          ? 'Folder selection cancelled.'
          : 'File selection cancelled.';
    }
    if (items.isEmpty) {
      return fromFolder
          ? 'No supported photos or videos found in that folder.'
          : 'No supported photos or videos in that selection.';
    }
    if (isTruncated) {
      return 'Loaded ${items.length} of $totalFound photos/videos. '
          '${fromFolder ? 'Folder' : 'File'} limit reached.';
    }
    return '${items.length} items ready.';
  }
}

/// Client for the separate native folder/files channel (V3.3/V3.4),
/// mirroring `ThumbnailClient`: fixed channel name, injectable for
/// tests, missing native side reads as cancelled, [PlatformException]s
/// (picker busy / scan failed) propagate to the caller. URIs and
/// file names are never logged.
class FolderPickerClient {
  static const channelName = 'com.example.date_resolver/folder';

  final MethodChannel _channel;

  FolderPickerClient({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  /// Opens the system folder picker and resolves the picked folder's
  /// top-level photos/videos natively (V3.3). Resolved items reuse the
  /// exact bridge map shape via [ResolvedMediaItem.fromMap].
  Future<FolderIngestResult> pickFolder() => _pick('pickFolder', true);

  /// Opens the system multi-file picker and resolves the picked
  /// photos/videos natively, preserving pick order (V3.4).
  Future<FolderIngestResult> pickFiles() => _pick('pickFiles', false);

  Future<FolderIngestResult> _pick(String method, bool fromFolder) async {
    final Map<dynamic, dynamic>? raw;
    try {
      raw = await _channel.invokeMapMethod<dynamic, dynamic>(method);
    } on MissingPluginException {
      return FolderIngestResult.cancelled(fromFolder: fromFolder);
    }
    if (raw == null) {
      return FolderIngestResult.cancelled(fromFolder: fromFolder);
    }
    final rawItems = (raw['items'] as List?) ?? const [];
    return FolderIngestResult(
      items: rawItems
          .whereType<Map>()
          .map((e) => ResolvedMediaItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalFound: (raw['totalFound'] as num?)?.toInt() ?? rawItems.length,
      isTruncated: raw['truncated'] as bool? ?? false,
      cancelled: false,
      fromFolder: fromFolder,
    );
  }
}
