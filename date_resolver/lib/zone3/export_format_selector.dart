import 'package:material_ui/material_ui.dart';

import '../zone1/export_format.dart';
import 'bridge_models.dart';
import 'quality_slider.dart';

// qualityLabel now lives with the slider; re-exported for existing callers.
export 'quality_slider.dart' show qualityLabel;

/// Whether the JPG quality slider applies for [format]. JPG always;
/// Keep Original only when the batch holds a JPG original; PNG never
/// (lossless). Pure helper so the rule is unit-testable without a widget.
bool qualitySliderEnabled(ExportFormat format, {required bool hasJpgOriginal}) {
  return switch (format) {
    ExportFormat.jpg => true,
    ExportFormat.png => false,
    ExportFormat.keepOriginal => hasJpgOriginal,
  };
}

/// True when [items] holds at least one JPG original (by sniffed hint,
/// else by known `.jpg` name extension). Used for the Keep Original
/// quality-slider rule.
bool batchHasJpgOriginal(List<ResolvedMediaItem> items) {
  return items.any((item) {
    final hint = item.realFormatHint?.trim().toUpperCase();
    return hint == 'JPG' ||
        hint == 'JPEG' ||
        knownExtensionOfName(item.originalName) == '.jpg';
  });
}

/// One-line read-only export summary shown on Dry Run (the choice itself
/// is made on Home; Dry Run keeps its Approve gate untouched).
String exportSummaryText(
  ExportFormat format,
  int quality, {
  bool hasJpgOriginal = false,
}) {
  final q = quality.clamp(1, 100);
  return switch (format) {
    ExportFormat.jpg => 'Export: JPG · Quality $q',
    ExportFormat.png => 'Export: PNG · Lossless (100%)',
    ExportFormat.keepOriginal => hasJpgOriginal
        ? 'Export: Keep Original Format · JPG quality $q'
        : 'Export: Keep Original Format · Lossless',
  };
}

/// Export format selector + JPG quality slider (V2.3). Display/control
/// only: Home owns format state, QualitySlider owns drag visuals,
/// Zone 1 owns naming/badges, Zone 2 encodes.
class ExportFormatSelector extends StatelessWidget {
  final ExportFormat format;
  final int quality;
  final bool hasJpgOriginal;
  final ValueChanged<ExportFormat> onFormatChanged;
  final ValueChanged<int> onQualityChanged;

  /// V2.4: fired once per slider drag end so Home can persist quality.
  final ValueChanged<int>? onQualityChangeEnd;

  const ExportFormatSelector({
    super.key,
    required this.format,
    required this.quality,
    required this.hasJpgOriginal,
    required this.onFormatChanged,
    required this.onQualityChanged,
    this.onQualityChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = qualitySliderEnabled(
      format,
      hasJpgOriginal: hasJpgOriginal,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.image_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Export Format',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final f in ExportFormat.values)
                    ChoiceChip(
                      label: Text(f.label),
                      selected: f == format,
                      onSelected: (_) => onFormatChanged(f),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (format == ExportFormat.png)
                const Row(
                  children: [
                    Icon(Icons.lock_outline, size: 16, color: Colors.grey),
                    SizedBox(width: 6),
                    Text(
                      'PNG is always lossless (100%).',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                )
              else if (enabled) ...[
                // Local-state slider: dragging rebuilds only this subtree.
                QualitySlider(
                  quality: quality,
                  onChanged: onQualityChanged,
                  onChangeEnd: onQualityChangeEnd,
                ),
                if (format == ExportFormat.keepOriginal)
                  const Text(
                    'Applies only to JPG originals in this batch.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ] else
                const Text(
                  'Lossless (100%) — quality applies only to JPG originals.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
