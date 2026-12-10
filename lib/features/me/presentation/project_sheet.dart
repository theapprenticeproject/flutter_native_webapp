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

/// One project in a bottom sheet (design M-ME-01, "project tapped"): its name,
/// how it stands, when it was sent, the work, and what TAP Buddy thinks. Work
/// that was not right also gets a warning and "Send again". It is the one place
/// to see all of it: before (8 Dec) a sheet led to a page by "See my work", and
/// the product team wanted to save the two taps.
class ProjectSheet extends StatelessWidget {
  const ProjectSheet({
    required this.project,
    required this.onSendAgain,
    required this.onClose,
    this.rules = const PointRules(),
    super.key,
  });

  final MyProject project;
  final VoidCallback onSendAgain;
  final VoidCallback onClose;

  /// The server's point rules: a valid work earns [PointRules.reviewValid].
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
    final pending = project.stage == FeedbackStage.waiting;
    final thinks = switch (project.stage) {
      FeedbackStage.waiting => l.projectThinksWaiting,
      _ => project.detailOf(l),
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The content scrolls when the window is short; "Send again" below it
            // always stays in view (product bug #7).
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(project.unitName, style: AppText.title()),
                        ),
                        IconButton(
                          tooltip: l.galleryClose,
                          onPressed: onClose,
                          icon: const Icon(Icons.close_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFF0F0F4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ProjectChip(project),
                    ),
                    const SizedBox(height: 8),
                    // Figma "Byline": a clock, the date, and for a finished project
                    // "· coin +N points"; a pending project has the points row below.
                    if (sent != null)
                      Row(
                        children: [
                          const AppIcon(
                            AppIcons.clock,
                            size: 18,
                            color: _secondary,
                          ),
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
                            Text(
                              finished,
                              style: AppText.body(color: _secondary),
                            ),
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
                      height: 180, // Figma "Photo"
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEEEF1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: url == null
                          ? const Icon(Icons.image_outlined, size: 36)
                          : Image.network(
                              url,
                              webHtmlElementStrategy:
                                  WebHtmlElementStrategy.fallback,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.image_outlined, size: 36),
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
                                rules.reviewValid > 0
                                    ? l.projectWarningPoints(rules.reviewValid)
                                    : l.projectWarning,
                                style: AppText.body(
                                  color: const Color(0xFF9A5B00),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (notRight) ...[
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
