import 'package:flutter/material.dart';

/// Where the chat scrolls to when a message comes in. Normally the bottom. When
/// a new step started, it stops at [stepTop] (the offset that puts the step's
/// first message right under the stepper), so the old messages scroll away above
/// it. A short step cannot reach that: it ends at the bottom ([max]).
double chatScrollTarget({required double max, required double? stepTop}) {
  if (stepTop == null) return max;
  return stepTop.clamp(0, max).toDouble();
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
