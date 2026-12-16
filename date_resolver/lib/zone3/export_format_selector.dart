import 'package:material_ui/material_ui.dart';

import '../zone1/export_format.dart';
import 'bridge_models.dart';
import 'home_section_card.dart';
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

/// Home pill label (V4.1): Zone 1's "Keep Original Format" renders as
/// "Original" on Home only; the summary/export contracts are unchanged.
String _pillLabel(ExportFormat f) => switch (f) {
  ExportFormat.jpg => 'JPG',
  ExportFormat.png => 'PNG',
  ExportFormat.keepOriginal => 'Original',
};

/// Export format selector + JPG quality slider (V2.3; V4.1 restyle).
/// Single-row outlined pills [JPG | PNG | Original]; PNG (and Keep
/// Original without JPG originals) shows a purple "Lossless (100%)"
/// badge beside Quality instead of a slider. Display/control only.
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

  Widget _qualityLosslessRow(BuildContext context) => Row(
    children: [
      const Text(
        'Quality',
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      const Spacer(),
      const Flexible(child: ValueBadge(text: 'Lossless (100%)')),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final enabled = qualitySliderEnabled(
      format,
      hasJpgOriginal: hasJpgOriginal,
    );
    return HomeSectionCard(
      icon: Icons.image_outlined,
      title: 'Export Format',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final f in ExportFormat.values) ...[
                Expanded(
                  child: OutlinedPill(
                    label: _pillLabel(f),
                    selected: f == format,
                    onPressed: () => onFormatChanged(f),
                  ),
                ),
                if (f != ExportFormat.values.last) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (format == ExportFormat.png)
            _qualityLosslessRow(context)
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
          ] else ...[
            _qualityLosslessRow(context),
            const Text(
              'Quality applies only to JPG originals.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }
}
