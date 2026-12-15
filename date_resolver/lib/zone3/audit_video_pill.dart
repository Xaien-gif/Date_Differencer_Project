import 'package:material_ui/material_ui.dart';

import 'plan_detail_row.dart';
import 'plan_display_format.dart';

/// V2.5 Audit video format pill, e.g. `Video: MP4 → Output: MP4`.
/// Extracted so `audit_file_card.dart` stays within the 170-line cap.
class AuditVideoPill extends StatelessWidget {
  final String? realFormatHint;
  final String targetName;

  const AuditVideoPill({
    super.key,
    required this.realFormatHint,
    required this.targetName,
  });

  @override
  Widget build(BuildContext context) {
    return PlanPill(
      text: detectedOutputLabel(
        realFormatHint: realFormatHint,
        targetName: targetName,
        isVideo: true,
      ),
      bg: Colors.blue.shade100,
      fg: Colors.blue.shade900,
    );
  }
}
