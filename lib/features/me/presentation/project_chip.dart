import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/me/my_projects.dart';
import '../../../domain/submission/feedback_state.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_icon.dart';
import '../project_text.dart';

/// The small state pill of a project (design M-ME-01): orange while the
/// feedback is pending, green when given, red when the work was not right.
/// Figma: 32 high, 18 medium text, a 16 icon, padding 12 x 4.
class ProjectChip extends StatelessWidget {
  const ProjectChip(this.project, {super.key});

  final MyProject project;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, asset) = switch (project.stage) {
      FeedbackStage.valid => (
        const Color(0xFFE7F7EE),
        AppTheme.successGreen,
        AppIcons.check,
      ),
      FeedbackStage.waiting || FeedbackStage.slow => (
        const Color(0xFFFDEBD2),
        const Color(0xFFB26A00),
        AppIcons.clock,
      ),
      FeedbackStage.notValid => (
        const Color(0xFFFBE4E4),
        AppTheme.dangerText,
        AppIcons.warning,
      ),
      FeedbackStage.notSent => (
        const Color(0xFFEDEDF3),
        AppTheme.subheadingColor,
        null,
      ),
    };
    return Container(
      key: const ValueKey('project-chip'),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          asset == null
              ? Icon(Icons.circle_outlined, size: 16, color: fg)
              : AppIcon(asset, size: 16, color: fg),
          const SizedBox(width: 4),
          Text(
            project.labelOf(context.l10n),
            style: AppText.heading(
              color: fg,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
