import 'package:flutter/material.dart';

import '../../models/activity_step.dart';

/// The first message of each step of the activity, so the step bar can take the
/// student back to it (product bugs #34 and #58). The first message noted for a
/// step stays its start.
class StepStarts {
  final Map<ActivityStep, String> _ids = {};

  void note(ActivityStep step, String messageId) =>
      _ids.putIfAbsent(step, () => messageId);

  String? startOf(ActivityStep step) => _ids[step];

  /// The thread was restarted: the old messages are gone.
  void clear() => _ids.clear();
}

/// A bubble that fades and slides in, so the chat feels like a conversation.
/// [animate] is false for messages that were on screen before (scrolling back
/// to them builds them again, and they must not play it twice).
class ChatAppear extends StatelessWidget {
  const ChatAppear({super.key, required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate) return Opacity(opacity: 1, child: child);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
