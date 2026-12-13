import 'media_item_model.dart';

/// Resolves post-conversion `.jpg` target filenames and avoids duplicates.
class CollisionResolver {
  const CollisionResolver._();

  static const String _fallbackStem = 'image';
  static const String _jpgExtension = '.jpg';

  /// Normalizes [originalName] into its base `.jpg` filename before collision checks.
  static String toJpgBaseName(String originalName) {
    final stem = _extractStem(originalName);
    return '$stem$_jpgExtension';
  }

  /// Assigns unique case-insensitive `.jpg` target names across [items].
  static List<DryRunItem> resolve(List<DryRunItem> items) {
    if (items.isEmpty) return const [];

    final usedLowerNames = <String>{};
    final resolved = <DryRunItem>[];

    for (final item in items) {
      final baseName = toJpgBaseName(item.originalName);
      final stem = baseName.substring(0, baseName.length - _jpgExtension.length);

      var candidate = baseName;
      var wasRenamed = false;
      var suffix = 1;

      while (usedLowerNames.contains(candidate.toLowerCase())) {
        candidate = '${stem}_$suffix$_jpgExtension';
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

  static String _extractStem(String originalName) {
    var trimmed = originalName.trim();
    final lastSlash = trimmed.lastIndexOf(RegExp(r'[/\\]'));
    if (lastSlash >= 0) {
      trimmed = trimmed.substring(lastSlash + 1).trim();
    }
    if (trimmed.isEmpty) return _fallbackStem;

    final dotIndex = trimmed.lastIndexOf('.');
    if (dotIndex == 0) {
      final afterDot = trimmed.substring(1).trim();
      return afterDot.isEmpty ? _fallbackStem : afterDot;
    }
    if (dotIndex > 0) {
      final stem = trimmed.substring(0, dotIndex).trim();
      return stem.isEmpty ? _fallbackStem : stem;
    }
    return trimmed;
  }
}
