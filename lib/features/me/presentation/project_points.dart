import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../domain/me/my_projects.dart';
import '../../../domain/submission/feedback_state.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_header.dart' show PointsCoin;

/// The points line of a project (design M-ME-01): "Points after feedback" while
/// the feedback is pending, "+N points" when it is valid, "+0 points" when the
/// work was not right. Nothing before the work is sent.
// shortcut: the Worker sends no points for each work, so a valid work shows the
// valid-review rule ([reviewPoints], from /app/config). Use the real number when
// the submission list has it.
class ProjectPoints extends StatelessWidget {
  const ProjectPoints(this.project, {this.reviewPoints = 0, super.key});

  final MyProject project;

  /// The points for a valid review. 0: the rule is not known.
  final int reviewPoints;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = switch (project.stage) {
      FeedbackStage.waiting || FeedbackStage.slow => l.mePointsAfterFeedback,
      FeedbackStage.valid when reviewPoints > 0 => l.meProjectPoints(
        reviewPoints,
      ),
      FeedbackStage.notValid => l.meProjectPoints(0),
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PointsCoin(size: 18),
        const SizedBox(width: 6),
        Text(text, style: AppText.body()),
      ],
    );
  }
}
