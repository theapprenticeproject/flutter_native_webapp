import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/me/my_projects.dart';
import '../../../domain/progress/progress_models.dart';
import '../../../domain/submission/feedback_state.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_header.dart' show PointsCoin;
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../project_text.dart';
import 'project_chip.dart';
import 'project_points.dart';

const _secondary = Color(0xFF6E6E7A);

/// One project in full (design M-ME-01): its state, when it was sent, the work,
/// and what TAP Buddy thinks. Work that was not right also gets a warning and a
/// way to send it again.
class ProjectPage extends StatelessWidget {
  const ProjectPage({
    required this.project,
    required this.onSendAgain,
    this.rules = const PointRules(),
    super.key,
  });

  final MyProject project;
  final VoidCallback onSendAgain;

  /// The server's point rules: the points of a valid work, and of a first try.
  final PointRules rules;

  String? _sent(BuildContext context) {
    final at = project.createdAt;
    if (at == null) return null;
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat('d MMM, h:mm a', locale).format(at.toLocal());
    } catch (_) {
      return DateFormat('d MMM, h:mm a').format(at.toLocal());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sent = _sent(context);
    final finished = finishedPointsText(l, project, rules.reviewValid);
    final url = project.viewUrl;
    final notRight = project.stage == FeedbackStage.notValid;
    final pending =
        project.stage == FeedbackStage.waiting ||
        project.stage == FeedbackStage.slow;
    final thinks = switch (project.stage) {
      FeedbackStage.waiting => l.projectThinksWaiting,
      _ => project.detailOf(l),
    };
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF0F0F4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(project.unitName, style: AppText.title()),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: ProjectChip(project)),
            const SizedBox(height: 8),
            // Figma "Byline": a clock, the date, and for a finished project
            // "· coin +N points"; a pending project has the points row below.
            if (sent != null)
              Row(
                children: [
                  const AppIcon(AppIcons.clock, size: 18, color: _secondary),
                  const SizedBox(width: 8),
                  Text(
                    l.projectShared(sent),
                    style: AppText.body(color: _secondary),
                  ),
                  if (finished != null) ...[
                    const SizedBox(width: 8),
                    Text('·', style: AppText.body(color: _secondary)),
                    const SizedBox(width: 8),
                    const PointsCoin(size: 18),
                    const SizedBox(width: 8),
                    Text(finished, style: AppText.body(color: _secondary)),
                  ],
                ],
              ),
            if (pending) ...[
              SizedBox(height: sent != null ? 4 : 0),
              ProjectPoints(project),
            ],
            const SizedBox(height: 16),
            Container(
              key: const ValueKey('project-photo'),
              height: 258, // Figma "Submission image"
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEF1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: url == null
                  ? const Icon(Icons.image_outlined, size: 40)
                  : Image.network(
                      url,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.image_outlined, size: 40),
                    ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppTheme.borderColor),
            const SizedBox(height: 14),
            Text(l.projectThinks, style: AppText.heading()),
            const SizedBox(height: 6),
            Text(thinks, style: AppText.body()),
            if (notRight) ...[
              const SizedBox(height: 14),
              // Figma "Caution": the points only come with a photo or a video.
              Container(
                key: const ValueKey('caution-box'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEFD6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF9A5B00)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppIcon(
                      AppIcons.warning,
                      size: 24,
                      color: Color(0xFF9A5B00),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rules.submissionFirstAttempt > 0
                            ? l.projectWarningPoints(
                                rules.submissionFirstAttempt,
                              )
                            : l.projectWarning,
                        style: AppText.body(color: const Color(0xFF9A5B00)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (project.stage == FeedbackStage.notValid) ...[
              const SizedBox(height: 14),
              AppPrimaryButton(
                label: l.projectSendAgain,
                onPressed: onSendAgain,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
