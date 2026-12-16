// lib/zone3/recovery_models.dart
// V2.4 crash-recovery snapshots (Zone 3 only): user settings plus one
// interrupted batch. Tolerant JSON parsing — corrupt/partial stored
// data falls back to locked V1 defaults, never throws. Zone 1 pure.
import '../zone1/export_format.dart';
import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';

int? _optInt(Object? v, int min, int max) {
  if (v is! num) return null;
  return v.toInt().clamp(min, max);
}

int _intOr(Object? v, int fallback, int min, int max) =>
    _optInt(v, min, max) ?? fallback;

/// Every user setting V2.4 persists across restarts (owner Q6).
class AppSettings {
  final int stepSec;
  final int pauseSec;
  final int gapSec;

  /// Custom timing numbers, kept even after a preset is tapped later.
  final int? customStepSec, customPauseSec, customGapSec;
  final String folderName;
  final List<String> recentFolders;
  final bool preserveGps;
  final bool preservePhotoDetails;
  final ExportFormat exportFormat;
  final int jpgQuality;
  final int? filenameLimit,
      previewLimit,
      customFilenameLimit,
      customPreviewLimit;

  const AppSettings({
    this.stepSec = 1,
    this.pauseSec = 30,
    this.gapSec = 180,
    this.customStepSec,
    this.customPauseSec,
    this.customGapSec,
    this.folderName = 'DateResolver',
    this.recentFolders = const ['DateResolver'],
    this.preserveGps = false,
    this.preservePhotoDetails = true,
    this.exportFormat = ExportFormat.jpg,
    this.jpgQuality = 90,
    this.filenameLimit,
    this.previewLimit,
    this.customFilenameLimit,
    this.customPreviewLimit,
  });

  TimelineSettings get timeline => TimelineSettings(
    stepOffsetSec: stepSec,
    sessionPauseThresholdSec: pauseSec,
    batchGapSec: gapSec,
  );

  DisplayLimits get displayLimits => DisplayLimits(
    filenameLimit: filenameLimit,
    previewLimit: previewLimit,
    customFilenameLimit: customFilenameLimit,
    customPreviewLimit: customPreviewLimit,
  );

  Map<String, Object?> toMap() => {
    'stepSec': stepSec,
    'pauseSec': pauseSec,
    'gapSec': gapSec,
    'customStepSec': customStepSec,
    'customPauseSec': customPauseSec,
    'customGapSec': customGapSec,
    'folderName': folderName,
    'recentFolders': recentFolders,
    'preserveGps': preserveGps,
    'preservePhotoDetails': preservePhotoDetails,
    'exportFormat': exportFormat.wireName,
    'jpgQuality': jpgQuality,
    'filenameLimit': filenameLimit,
    'previewLimit': previewLimit,
    'customFilenameLimit': customFilenameLimit,
    'customPreviewLimit': customPreviewLimit,
  };

  factory AppSettings.fromMap(Map<String, dynamic> m) {
    final folder = (m['folderName'] as String?)?.trim() ?? '';
    final recents = <String>[];
    final rawRecents = m['recentFolders'];
    if (rawRecents is List) {
      for (final r in rawRecents) {
        final name = r.toString().trim();
        if (name.isNotEmpty && !recents.contains(name)) recents.add(name);
        if (recents.length >= 6) break; // V4.1: max-6 presets
      }
    }
    return AppSettings(
      stepSec: _intOr(m['stepSec'], 1, 1, 3600),
      pauseSec: _intOr(m['pauseSec'], 30, 0, 3600),
      gapSec: _intOr(m['gapSec'], 180, 0, 86400),
      customStepSec: _optInt(m['customStepSec'], 1, 3600),
      customPauseSec: _optInt(m['customPauseSec'], 0, 3600),
      customGapSec: _optInt(m['customGapSec'], 0, 86400),
      folderName: folder.isEmpty ? 'DateResolver' : folder,
      recentFolders: recents.isEmpty ? const ['DateResolver'] : recents,
      preserveGps: m['preserveGps'] == true,
      preservePhotoDetails: m['preservePhotoDetails'] != false,
      exportFormat: ExportFormat.fromWire(m['exportFormat']),
      jpgQuality: _intOr(m['jpgQuality'], 90, 1, 100),
      filenameLimit: _optInt(m['filenameLimit'], 1, 9999),
      previewLimit: _optInt(m['previewLimit'], 1, 9999),
      customFilenameLimit: _optInt(m['customFilenameLimit'], 1, 9999),
      customPreviewLimit: _optInt(m['customPreviewLimit'], 1, 9999),
    );
  }
}

/// One interrupted batch: resolved items + the settings frozen when
/// the user entered Dry Run + how many plan items already finished
/// exporting (the attempted prefix, updated per progress event).
class InterruptedBatch {
  final List<ResolvedMediaItem> resolvedItems;
  final AppSettings settings;
  int completedCount;

  InterruptedBatch({
    required this.resolvedItems,
    required this.settings,
    this.completedCount = 0,
  });

  int get total => resolvedItems.length;
  int get remaining => (total - completedCount).clamp(0, total);

  Map<String, Object?> toMap() => {
    'settings': settings.toMap(),
    'completedCount': completedCount,
    'items': resolvedItems.map(resolvedToMap).toList(),
  };

  /// Null when the snapshot is unusable (no readable items), so the
  /// caller simply offers no resume instead of crashing.
  static InterruptedBatch? tryFromMap(Map<String, dynamic> m) {
    final rawItems = m['items'];
    if (rawItems is! List) return null;
    final items = <ResolvedMediaItem>[];
    for (var i = 0; i < rawItems.length; i++) {
      final parsed = resolvedFromOrNull(rawItems[i], i);
      if (parsed != null) items.add(parsed);
    }
    if (items.isEmpty) return null;
    final rawSettings = m['settings'];
    return InterruptedBatch(
      resolvedItems: items,
      settings: rawSettings is Map
          ? AppSettings.fromMap(Map<String, dynamic>.from(rawSettings))
          : const AppSettings(),
      completedCount: _intOr(m['completedCount'], 0, 0, items.length),
    );
  }
}

Map<String, Object?> resolvedToMap(ResolvedMediaItem r) => {
  'incomingOrder': r.incomingOrder,
  'uriString': r.uriString,
  'originalName': r.originalName,
  'dateModifiedSec': r.dateModifiedSec,
  'mediaStoreId': r.mediaStoreId,
  'realFormatHint': r.realFormatHint,
  'isAnimated': r.isAnimated,
  'isVideo': r.isVideo,
  'embeddedDateTimeOriginalSec': r.embeddedDateTimeOriginalSec,
  'embeddedDateTimeDigitizedSec': r.embeddedDateTimeDigitizedSec,
  'embeddedGpsDateStamp': r.embeddedGpsDateStamp,
  'embeddedMediaCreatedSec': r.embeddedMediaCreatedSec,
  'dateAddedSec': r.dateAddedSec,
};

ResolvedMediaItem? resolvedFromOrNull(Object? raw, int fallbackOrder) {
  if (raw is! Map) return null;
  final m = Map<String, dynamic>.from(raw);
  final uri = m['uriString'] as String?;
  final name = m['originalName'] as String?;
  if (uri == null || uri.isEmpty || name == null || name.isEmpty) {
    return null;
  }
  return ResolvedMediaItem(
    incomingOrder: _intOr(m['incomingOrder'], fallbackOrder, 0, 1 << 30),
    uriString: uri,
    originalName: name,
    dateModifiedSec: _intOr(m['dateModifiedSec'], 0, 0, 1 << 40),
    mediaStoreId: _optInt(m['mediaStoreId'], 0, 1 << 40),
    realFormatHint: m['realFormatHint'] as String?,
    isAnimated: m['isAnimated'] == true,
    isVideo: m['isVideo'] == true,
    embeddedDateTimeOriginalSec: _optInt(
      m['embeddedDateTimeOriginalSec'],
      0,
      1 << 40,
    ),
    embeddedDateTimeDigitizedSec: _optInt(
      m['embeddedDateTimeDigitizedSec'],
      0,
      1 << 40,
    ),
    embeddedGpsDateStamp: m['embeddedGpsDateStamp'] as String?,
    embeddedMediaCreatedSec: _optInt(m['embeddedMediaCreatedSec'], 0, 1 << 40),
    dateAddedSec: _optInt(m['dateAddedSec'], 0, 1 << 40),
  );
}