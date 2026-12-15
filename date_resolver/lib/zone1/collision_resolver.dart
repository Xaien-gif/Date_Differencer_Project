import 'export_format.dart';
import 'media_item_model.dart';

/// Resolves target filenames for the chosen export format and avoids duplicates.
class CollisionResolver {
  const CollisionResolver._();

  static const String _fallbackStem = 'image';
  static const String _videoFallbackStem = 'video';
  static const String _jpgExtension = '.jpg';

  /// Normalizes [originalName] into its base `.jpg` filename before collision checks.
  static String toJpgBaseName(String originalName) {
    final stem = _extractStem(originalName);
    return '$stem$_jpgExtension';
  }

  /// Base target name of [item] for [format]: stem of the original name plus
  /// the resolved extension (sniffed format wins in keep-original mode).
  static String toBaseName(DryRunItem item, ExportFormat format) {
    final ext = targetExtension(
      format: format,
      realFormatHint: item.realFormatHint,
      originalName: item.originalName,
      isVideo: item.isVideo,
    );
    final stem = _extractStem(item.originalName,
        fallback: item.isVideo ? _videoFallbackStem : _fallbackStem);
    return '$stem$ext';
  }

  /// Assigns unique case-insensitive target names across [items].
  static List<DryRunItem> resolve(
    List<DryRunItem> items, {
    ExportFormat exportFormat = ExportFormat.jpg,
  }) {
    if (items.isEmpty) return const [];

    final usedLowerNames = <String>{};
    final resolved = <DryRunItem>[];

    for (final item in items) {
      final baseName = toBaseName(item, exportFormat);
      final ext = baseName.substring(baseName.lastIndexOf('.'));
      final stem = baseName.substring(0, baseName.length - ext.length);

      var candidate = baseName;
      var wasRenamed = false;
      var suffix = 1;

      while (usedLowerNames.contains(candidate.toLowerCase())) {
        candidate = '${stem}_$suffix$ext';
        wasRenamed = true;
        suffix++;
      }

      usedLowerNames.add(candidate.toLowerCase());
      final badges = wasRenamed &&
              !item.warningBadges.contains(WarningBadge.collisionRename)
          ? [...item.warningBadges, WarningBadge.collisionRename]
          : item.warningBadges;

      resolved.add(item.copyWith(targetName: candidate, warningBadges: badges));
    }

    return List.unmodifiable(resolved);
  }

  static String _extractStem(String originalName, {String fallback = _fallbackStem}) {
    var trimmed = originalName.trim();
    final lastSlash = trimmed.lastIndexOf(RegExp(r'[/\\]'));
    if (lastSlash >= 0) {
      trimmed = trimmed.substring(lastSlash + 1).trim();
    }
    if (trimmed.isEmpty) return fallback;

    final dotIndex = trimmed.lastIndexOf('.');
    if (dotIndex == 0) {
      final afterDot = trimmed.substring(1).trim();
      return afterDot.isEmpty ? fallback : afterDot;
    }
    if (dotIndex > 0) {
      final stem = trimmed.substring(0, dotIndex).trim();
      return stem.isEmpty ? fallback : stem;
    }
    return trimmed;
  }
}
