// Display-only formatting helpers for the Dry Run preview (Phase A).
//
// Pure presentation: no timeline math, no file I/O, and truncation here
// never changes the real filename used for export.

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Big preview number: `#1` = final resolved position (1-based index in
/// the Zone 1 sorted plan). Numbering locked by owner 2026-12-14 (big
/// number = final position, incoming share order shown small); plain
/// `#n` with no zero-padding per owner adjustment 2026-12-15.
String formatFinalNumber(int zeroBasedIndex) => '#${zeroBasedIndex + 1}';

/// Readable local date, seconds kept: `Dec 14, 2026 · 07:40:03 AM`.
/// Abbreviated month keeps the date on one line beside the 130dp label.
/// Uses the device timezone (local [DateTime]). Non-positive = unknown.
String formatReadableDate(int sec) {
  if (sec <= 0) return 'Unknown';
  final d = DateTime.fromMillisecondsSinceEpoch(sec * 1000);
  String p(int n) => n.toString().padLeft(2, '0');
  final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final ampm = d.hour < 12 ? 'AM' : 'PM';
  return '${_monthNames[d.month - 1]} ${d.day}, ${d.year} · '
      '${p(hour12)}:${p(d.minute)}:${p(d.second)} $ampm';
}

/// Middle-truncates long names for display only, e.g.
/// `c0c60eba...360937.jpg`. Tail keeps the extension visible.
String middleTruncateFilename(String name) {
  const limit = 24;
  const head = 8;
  const tail = 10;
  if (name.length <= limit) return name;
  return '${name.substring(0, head)}...${name.substring(name.length - tail)}';
}

/// Makes a long single-token [name] breakable mid-word by inserting an
/// invisible zero-width space after every stem character (owner fix
/// 2026-12-15): without break opportunities the paragraph breaker moves
/// the whole token to line 2 when it fits there, leaving `#7 · FileName:`
/// alone on line 1. With them the name starts right after the prefix and
/// only the overflow tail wraps. The extension (`.jpg`/`.png`) carries NO
/// break points, so it always moves to the next line whole — never split
/// as `.jp` + `g`. Short names are returned unchanged.
String breakableFilename(String name) {
  if (name.length <= 16) return name;
  final dot = name.lastIndexOf('.');
  final hasExt = dot > 0 && dot < name.length - 1 && name.length - dot <= 5;
  final stem = hasExt ? name.substring(0, dot) : name;
  final ext = hasExt ? name.substring(dot) : '';
  return '${stem.split('').join('\u200B')}$ext';
}

/// Detected→Output pill text (V2.3). Output format comes from the
/// plan's [targetName] extension — Zone 1 already resolved it from the
/// chosen export format — so the pill is correct for JPG, PNG, and
/// Keep Original alike. No hint reads `Output: X`; same-format reads
/// `Format: X`; changed reads `Detected: X → Output: Y`.
String detectedOutputLabel({
  required String? realFormatHint,
  required String targetName,
  bool isVideo = false,
}) {
  final hint = realFormatHint?.trim().toUpperCase() ?? '';
  final dot = targetName.lastIndexOf('.');
  final ext = dot > 0 && dot < targetName.length - 1
      ? targetName.substring(dot + 1).trim().toUpperCase()
      : '';
  final output = ext == 'JPEG' ? 'JPG' : ext.isEmpty ? 'JPG' : ext;
  if (isVideo) {
    final v = hint.isEmpty ? output : hint;
    return 'Video: $v → Output: $output';
  }
  if (hint.isEmpty) return 'Output: $output';
  return hint == output ? 'Format: $hint' : 'Detected: $hint → Output: $output';
}

/// Timeline adjustment pill text, e.g. `+1s`, `+7s`, `+3m`, `-2s`.
String formatAdjustment(int diffSec) {
  final sign = diffSec < 0 ? '-' : '+';
  final abs = diffSec.abs();
  if (abs < 60) return '$sign${abs}s';
  final minutes = abs ~/ 60;
  final seconds = abs % 60;
  return seconds == 0 ? '$sign${minutes}m' : '$sign${minutes}m ${seconds}s';
}
