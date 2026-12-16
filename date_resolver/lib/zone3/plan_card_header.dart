import 'package:material_ui/material_ui.dart';

import '../zone1/media_item_model.dart';
import 'bridge_models.dart';
import 'display_limits.dart';
import 'plan_card_badges.dart';
import 'plan_detail_row.dart';
import 'plan_display_format.dart';

/// Preview-card header text block, extracted from PlanCard for V3.2 so
/// the card gains a left thumbnail without growing past the line cap:
/// line 1 is `#n · FileName: ...`, line 2 is the Detected/Output pill
/// plus any warning badges. Conversion badges are not repeated as chips
/// (the pill shows them); the WEBP EXIF warning badge stays visible.
/// Display only — never changes export names or times.
class PlanCardHeader extends StatelessWidget {
  final int index;
  final DryRunItem item;
  final ResolvedMediaItem? resolved;
  final TimelineSettings settings;
  final int? filenameLimit;

  const PlanCardHeader({
    super.key,
    required this.index,
    required this.item,
    required this.resolved,
    required this.settings,
    this.filenameLimit,
  });

  @override
  Widget build(BuildContext context) {
    final badges = item.warningBadges
        .where(
          (b) => b != WarningBadge.webpToJpg && b != WarningBadge.webpToPng,
        )
        .toList();
    final bigNumberStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Colors.purple.shade700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: formatFinalNumber(index), style: bigNumberStyle),
              const TextSpan(
                text: ' · ',
                style: TextStyle(color: Colors.grey),
              ),
              TextSpan(
                text:
                    'FileName: ${filenameLimit == null ? breakableFilename(item.originalName) : limitFilename(item.originalName, filenameLimit)}',
              ),
            ],
          ),
          maxLines: filenameLimit == null ? null : 1,
          overflow: filenameLimit == null
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 7),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            PlanPill(
              text: detectedOutputLabel(
                realFormatHint: item.realFormatHint ?? resolved?.realFormatHint,
                targetName: item.targetName,
                isVideo: item.isVideo,
              ),
              bg: Colors.purple.shade100,
              fg: Colors.purple.shade900,
            ),
            if (badges.isNotEmpty)
              PlanCardBadges(badges: badges, settings: settings),
          ],
        ),
      ],
    );
  }
}
