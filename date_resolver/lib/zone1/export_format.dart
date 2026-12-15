// Export format choice (V2.3) and pure target-extension resolution.
//
// Zone 1 only: no Flutter UI, no Android, no file I/O. The same wire
// names are sent to Zone 2 per export item (`jpg` / `png` /
// `keepOriginal`); missing or unknown values fall back to JPG, which
// keeps the pre-V2.3 contract working unchanged.

/// What the exported file should become.
enum ExportFormat {
  jpg,
  png,
  keepOriginal;

  /// Stable string sent across the bridge to Zone 2.
  String get wireName => switch (this) {
        ExportFormat.jpg => 'jpg',
        ExportFormat.png => 'png',
        ExportFormat.keepOriginal => 'keepOriginal',
      };

  /// Short human label for selectors and summaries.
  String get label => switch (this) {
        ExportFormat.jpg => 'JPG',
        ExportFormat.png => 'PNG',
        ExportFormat.keepOriginal => 'Keep Original Format',
      };

  /// Parses a bridge wire value; anything unknown means JPG (V1 default).
  static ExportFormat fromWire(Object? value) {
    final v = value?.toString().trim().toLowerCase();
    return switch (v) {
      'png' => ExportFormat.png,
      'keeporiginal' || 'keep_original' || 'keep' =>
        ExportFormat.keepOriginal,
      _ => ExportFormat.jpg,
    };
  }
}

/// Normalises a sniffed format hint (`JPG`, `WEBP`, ...) to a clean
/// extension like `.webp`, or an empty string when unknown/unsupported.
String extensionForFormatHint(String? hint) {
  return switch (hint?.trim().toUpperCase()) {
    'JPG' || 'JPEG' => '.jpg',
    'PNG' => '.png',
    'WEBP' => '.webp',
    'HEIC' || 'HEIF' => '.heic',
    'GIF' => '.gif',
    'BMP' => '.bmp',
    'AVIF' => '.avif',
    'MP4' || 'M4V' => '.mp4',
    'MOV' => '.mov', 'WEBM' => '.webm', 'MKV' => '.mkv',
    '3GP' || '3GPP' => '.3gp', 'AVI' => '.avi',
    _ => '',
  };
}

/// Known image extension of [originalName] (path stripped), normalised
/// to lowercase with `.jpeg` becoming `.jpg`; empty when not a known
/// image extension. Pure string logic — never touches the filesystem.
String knownExtensionOfName(String originalName) {
  var name = originalName.trim();
  final slash = name.lastIndexOf(RegExp(r'[/\\]'));
  if (slash >= 0) name = name.substring(slash + 1).trim();
  final dot = name.lastIndexOf('.');
  if (dot <= 0 || dot == name.length - 1) return '';
  final ext = name.substring(dot).toLowerCase();
  return switch (ext) {
    '.jpg' || '.jpeg' => '.jpg',
    '.png' || '.webp' || '.gif' || '.bmp' || '.avif' || '.heic' ||
    '.heif' =>
      ext == '.heif' ? '.heic' : ext,
    '.mp4' || '.m4v' || '.mov' || '.webm' || '.mkv' || '.3gp' ||
    '.3gpp' || '.avi' =>
      ext,
    _ => '',
  };
}

/// The extension a target file name must carry for [format].
/// Keep-original prefers the sniffed real format (a misnamed WEBP
/// called `.jpg` stays `.webp`), then the original name's known
/// extension, and finally falls back to `.jpg`.
String targetExtension({
  required ExportFormat format,
  String? realFormatHint,
  required String originalName,
  bool isVideo = false,
}) {
  if (isVideo) {
    final fromHint = extensionForFormatHint(realFormatHint);
    if (fromHint.isNotEmpty) return fromHint;
    const videoExts = {'.mp4', '.m4v', '.mov', '.webm', '.mkv', '.3gp', '.3gpp', '.avi'};
    final fromName = knownExtensionOfName(originalName);
    return videoExts.contains(fromName) ? fromName : '.mp4';
  }
  return switch (format) {
    ExportFormat.jpg => '.jpg',
    ExportFormat.png => '.png',
    ExportFormat.keepOriginal =>
      _keepOriginalExtension(realFormatHint, originalName),
  };
}

String _keepOriginalExtension(String? hint, String originalName) {
  final fromHint = extensionForFormatHint(hint);
  if (fromHint.isNotEmpty) return fromHint;
  final fromName = knownExtensionOfName(originalName);
  return fromName.isNotEmpty ? fromName : '.jpg';
}
