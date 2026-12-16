import 'package:material_ui/material_ui.dart';

import 'custom_limit_dialog.dart';
import 'display_limits.dart';
import 'home_section_card.dart';
import 'home_slider_row.dart';

/// V4.1 Display Limiters card: Filename length / Preview files as
/// smooth sliders with a Custom pill per row. The far-right end of
/// each slider is the `null` sentinel (Full name / All files), so
/// numeric choices keep the Custom pill highlighted. Display-only —
/// commits fire on drag end and never rebuild the plan or export.
class DisplayLimitControls extends StatelessWidget {
  final DisplayLimits limits;
  final ValueChanged<DisplayLimits> onChanged;

  const DisplayLimitControls({
    super.key,
    required this.limits,
    required this.onChanged,
  });

  static const double _nameFullAt = 31; // 5..30 chars, 31 = Full name
  static const double _previewAllAt = 51; // 5..50 files, 51 = All files

  @override
  Widget build(BuildContext context) => HomeSectionCard(
    icon: Icons.photo_library_outlined,
    title: 'Display Limiters',
    subtitle: 'Control what to show in previews.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSliderRow(
          title: 'Filename length',
          subtitle: 'Shorten names on preview cards only.',
          value: (limits.filenameLimit ?? _nameFullAt.toInt()).toDouble(),
          min: 5, max: _nameFullAt, divisions: 26,
          badgeLabel: (v) => v.round() >= _nameFullAt ? 'Full name' : '${v.round()} chars',
          minLabel: '5 chars', maxLabel: 'Full name',
          customKey: const ValueKey('name-limit-custom'),
          customSelected: limits.customFilenameLimit != null &&
              limits.filenameLimit == limits.customFilenameLimit,
          onCustomTap: () async {
            final v = await askCustomLimit(context, 'Filename length', limits.customFilenameLimit);
            if (v != null) onChanged(limits.selectCustomFilename(v));
          },
          onCommit: (v) => onChanged(limits.selectFilename(
              v.round() >= _nameFullAt ? null : v.round())),
        ),
        const SizedBox(height: 16),
        HomeSliderRow(
          title: 'Preview files',
          subtitle: 'Limit cards shown on screen.',
          value: (limits.previewLimit ?? _previewAllAt.toInt()).toDouble(),
          min: 5, max: _previewAllAt, divisions: 46,
          badgeLabel: (v) => v.round() >= _previewAllAt ? 'All files' : '${v.round()} files',
          minLabel: '5 files', maxLabel: 'All files',
          customKey: const ValueKey('preview-limit-custom'),
          customSelected: limits.customPreviewLimit != null &&
              limits.previewLimit == limits.customPreviewLimit,
          onCustomTap: () async {
            final v = await askCustomLimit(context, 'Preview file count', limits.customPreviewLimit);
            if (v != null) onChanged(limits.selectCustomPreview(v));
          },
          onCommit: (v) => onChanged(limits.selectPreview(
              v.round() >= _previewAllAt ? null : v.round())),
        ),
      ],
    ),
  );
}
