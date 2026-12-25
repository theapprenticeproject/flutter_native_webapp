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

  String? _firstId;
  int _count = 0;

  /// Call after every change of the thread with the ids of its messages. A step
  /// starts at the first message after [stepChanged]. A thread whose first
  /// message changed was replaced (Watch swaps the start page for the video, one
  /// message for one), so the old starts are dropped. Returns true when the
  /// thread changed.
  bool sync(List<String> ids, ActivityStep? step, {required bool stepChanged}) {
    final first = ids.isEmpty ? null : ids.first;
    final replaced = first != _firstId;
    if (replaced) _ids.clear();
    final before = replaced ? 0 : _count;
    final changed = replaced || ids.length != _count;
    _firstId = first;
    _count = ids.length;
    if (changed && step != null && ids.isNotEmpty) {
      note(step, stepChanged && ids.length > before ? ids[before] : ids.first);
    }
    return changed;
  }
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
    // The same widgets whether it animates or not: when [animate] turns false
    // (after the entrance) the child must stay the same, or it is built again.
    // The video card was, and its player started again from 0.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: animate ? const Duration(milliseconds: 280) : Duration.zero,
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
