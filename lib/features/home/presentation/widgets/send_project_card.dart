import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_header.dart' show ActivityPointsCoin;
import 'activity_card.dart';

/// The video and the quiz are done and there is no work yet (R-4, R-66).
/// The points of the activity show when the server tells them (Figma "Card v2").
class SendProjectCard extends StatelessWidget {
  final String courseDisplay;
  final String unitName;
  final String? thumbnailUrl;
  final VoidCallback onSend;
  final int? points;

  const SendProjectCard({
    super.key,
    required this.courseDisplay,
    required this.unitName,
    required this.onSend,
    this.thumbnailUrl,
    this.points,
  });

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      title: unitName,
      thumbnailUrl: thumbnailUrl,
      status: ActivityStatusPill(
        icon: Icons.assignment_outlined,
        text: context.l10n.homeToDoSend,
      ),
      chip: points == null
          ? null
          : ActivityChip(
              leading: const ActivityPointsCoin(size: 16),
              text: context.l10n.homePointsPill(points!),
            ),
      buttonLabel: context.l10n.homeSendProject,
      onPressed: onSend,
    );
  }
}
