import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_header.dart' show ActivityPointsCoin;
import 'activity_card.dart';

/// The video and the work are done and the quiz is not.
/// The points of the activity show when the server tells them (Figma "Card v2").
class QuizPendingCard extends StatelessWidget {
  final String courseDisplay;
  final String unitName;
  final String? thumbnailUrl;
  final VoidCallback onStartQuiz;
  final int? points;

  const QuizPendingCard({
    super.key,
    required this.courseDisplay,
    required this.unitName,
    required this.onStartQuiz,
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
        text: context.l10n.homePendingQuiz,
      ),
      chip: points == null
          ? null
          : ActivityChip(
              leading: const ActivityPointsCoin(size: 16),
              text: context.l10n.homePointsPill(points!),
            ),
      buttonLabel: context.l10n.homeStartQuiz,
      onPressed: onStartQuiz,
    );
  }
}
