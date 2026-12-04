import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../domain/me/my_projects.dart';
import '../../../domain/submission/feedback_state.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_header.dart' show PointsCoin;

const _secondary = Color(0xFF6E6E7A);

/// The points of a finished project, for the date row of the page (Figma
/// M-ME-01: "Shared 5 Sep, 6:10 pm · +40 points"): "+N points" when the
/// feedback is valid, "+0 points" when the work was not right, else null.
// shortcut: the Worker sends no reliable points for each work (a valid work
// came with 0), so a valid work shows the valid-review rule ([reviewPoints],
// from /app/config). Use the real number when the submission list has it.
String? finishedPointsText(
  AppLocalizations l,
  MyProject project,
  int reviewPoints,
) => switch (project.stage) {
  FeedbackStage.valid when reviewPoints > 0 => l.meProjectPoints(reviewPoints),
  FeedbackStage.notValid => l.meProjectPoints(0),
  _ => null,
};

/// The coin row of a project that waits for feedback: "Points after feedback".
/// Nothing in any other state.
class ProjectPoints extends StatelessWidget {
  const ProjectPoints(this.project, {super.key});

  final MyProject project;

  @override
  Widget build(BuildContext context) {
    if (project.stage != FeedbackStage.waiting &&
        project.stage != FeedbackStage.slow) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PointsCoin(size: 18),
        const SizedBox(width: 8),
        Text(
          context.l10n.mePointsAfterFeedback,
          style: AppText.body(color: _secondary),
        ),
      ],
    );
  }
}
