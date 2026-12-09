import 'package:flutter/material.dart';
import '../../../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_header.dart' show ActivityPointsCoin;
import 'activity_card.dart';

/// The work is sent and the student waits for feedback (R-4, R-68). There is
/// nothing to do, so the card has no button (product team, 8 Dec: "Check again"
/// did nothing the student could see). Home reloads when the student comes
/// back to it (the tab, or opening the app again); it does not poll.
class SubmissionPendingCard extends ConsumerWidget {
  const SubmissionPendingCard({
    super.key,
    required this.courseDisplay,
    required this.unitName,
    this.ready = false,
    this.onOpen,
    this.thumbnailUrl,
    this.points,
  });

  final String courseDisplay;
  final String unitName;

  /// The feedback is valid and waiting to be seen (R-68): the button opens it.
  final bool ready;
  final VoidCallback? onOpen;
  final String? thumbnailUrl;

  /// The points of the activity, when the server tells them (Figma "Card v2").
  final int? points;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ActivityCard(
      title: unitName,
      thumbnailUrl: thumbnailUrl,
      status: ActivityStatusPill(
        icon: ready
            ? Icons.check_circle_outline_rounded
            : Icons.schedule_rounded,
        text: ready ? l.homeFeedbackReady : l.homePendingFeedback,
      ),
      chip: points == null
          ? null
          : ActivityChip(
              leading: const ActivityPointsCoin(size: 16),
              text: l.homePointsPill(points!),
            ),
      body: ready ? l.homeFeedbackReadyText : l.homeFeedbackWaitingText,
      buttonLabel: ready ? l.homeSeeFeedback : null,
      onPressed: ready ? onOpen : null,
    );
  }
}
