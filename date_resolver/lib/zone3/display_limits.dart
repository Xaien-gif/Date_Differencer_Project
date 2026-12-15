import 'dart:math' as math;

/// Phase C display limiters (owner 2026-12-15, Zone 3 presentation only).
///
/// Two independent display-only limits:
/// - filename limit: max characters of the filename STEM shown (before
///   the extension) on preview cards (presets 5/7/10/15 + manual + Full).
///   `null` = Full = the complete, untruncated filename. Display only —
///   never changes the real/exported name.
/// - preview limit: max cards rendered on screen (presets 5/7/15/20 +
///   manual + Full). `null` = Full = every card. Never limits the plan,
///   processing, export, or audit — Approve always exports all files.
const List<int> filenameLimitPresets = [5, 7, 10, 15];
const List<int> previewLimitPresets = [5, 7, 15, 20];

/// Immutable limiter selection held by Home and passed to Dry Run.
class DisplayLimits {
  final int? filenameLimit;
  final int? previewLimit;
  final int? customFilenameLimit;
  final int? customPreviewLimit;

  const DisplayLimits({
    this.filenameLimit,
    this.previewLimit,
    this.customFilenameLimit,
    this.customPreviewLimit,
  });

  DisplayLimits selectFilename(int? value) => DisplayLimits(
    filenameLimit: value,
    previewLimit: previewLimit,
    customFilenameLimit: customFilenameLimit,
    customPreviewLimit: customPreviewLimit,
  );

  DisplayLimits selectPreview(int? value) => DisplayLimits(
    filenameLimit: filenameLimit,
    previewLimit: value,
    customFilenameLimit: customFilenameLimit,
    customPreviewLimit: customPreviewLimit,
  );

  DisplayLimits selectCustomFilename(int value) => DisplayLimits(
    filenameLimit: value,
    previewLimit: previewLimit,
    customFilenameLimit: value,
    customPreviewLimit: customPreviewLimit,
  );

  DisplayLimits selectCustomPreview(int value) => DisplayLimits(
    filenameLimit: filenameLimit,
    previewLimit: value,
    customFilenameLimit: customFilenameLimit,
    customPreviewLimit: value,
  );
}

/// Truncates only the STEM of [name] (part before the last `.ext`) to
/// [limit] characters as `firstN...ext` — e.g. limit 7 on
/// `f48f0793abc.png` gives `f48f079...png`. The full extension is always
/// kept intact (owner fix 2026-12-15: no more `f4...ng` chopping). Stems
/// already within the limit show unchanged (no `...` added).
/// `null`/non-positive limit = Full: [name] is returned verbatim, so
/// cards show the complete filename (wrapping is left to the widgets).
String limitFilename(String name, int? limit) {
  if (limit == null || limit <= 0) return name;
  final dot = name.lastIndexOf('.');
  final hasExt = dot > 0 && dot < name.length - 1;
  final stem = hasExt ? name.substring(0, dot) : name;
  final ext = hasExt ? name.substring(dot + 1) : '';
  if (stem.length <= limit) return name;
  return '${stem.substring(0, limit)}...$ext';
}

/// Cards to render for [total] plan items under preview [limit].
int visiblePlanCount(int total, int? limit) {
  if (limit == null || limit <= 0) return total;
  return math.min(limit, total);
}

/// `Showing 15 of 150 files`, or null when nothing is hidden (Full, or
/// the limit covers the whole plan) so screens show no nag text.
String? showingText(int total, int? limit) {
  final visible = visiblePlanCount(total, limit);
  if (visible >= total) return null;
  return 'Showing $visible of $total files';
}

/// Single subtle hint shown once at the top of a preview list (owner
/// redesign 2026-12-15) instead of repeating "Tap card..." on every card:
/// `Showing 7 of 13 files · Tap any card for raw fields`, or just the tap
/// hint when all files are shown.
String previewHintText(int total, int? limit) {
  final showing = showingText(total, limit);
  final hint = 'Tap any card for raw fields';
  return showing == null ? hint : '$showing · $hint';
}
