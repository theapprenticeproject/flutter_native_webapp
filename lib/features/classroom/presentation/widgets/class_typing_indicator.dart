import 'package:flutter/material.dart';

/// "TAP Buddy is writing": the TAP Buddy face and the Figma "Typing Indicator/
/// mobile" (a 64 x 32 pill with three 8 px dots), on the left (PM, Dec 2026).
/// The chat shows it as a `loading` message and removes it when the next
/// message comes up.
class ClassTypingIndicator extends StatefulWidget {
  const ClassTypingIndicator({super.key});

  @override
  State<ClassTypingIndicator> createState() => _ClassTypingIndicatorState();
}

class _ClassTypingIndicatorState extends State<ClassTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(int i) {
    // Each dot is 8 in a fixed 8 slot, so the dots stay 12 apart while they pulse.
    final t = (_controller.value + i * 0.2) % 1.0;
    final size = 8 * (0.6 + 0.4 * (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0));
    return SizedBox(
      width: 8,
      height: 8,
      child: Center(
        child: Container(
          key: const ValueKey('typing-dot'),
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Color(0xFF6E6E7A),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        key: const ValueKey('typing-avatar'),
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFE8E8FB),
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/onboarding/TAP-bot.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.smart_toy_rounded, size: 24),
        ),
      ),
      const SizedBox(width: 8),
      Container(
        key: const ValueKey('typing-pill'),
        width: 64,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEF1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (var i = 0; i < 3; i++) _dot(i)],
          ),
        ),
      ),
    ],
  );
}
