import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A circle with a dashed ring (Figma: the skipped "Make (later)" step, and the
/// ring around a project that waits for a redo). [fill] is the colour inside.
class DashedCircle extends StatelessWidget {
  const DashedCircle({
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 1.5,
    this.dash = 3,
    this.gap = 2,
    this.fill,
    this.child,
  });

  final double size;
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final Color? fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      // In front, so the fill does not hide the inner half of the line.
      foregroundPainter: _RingPainter(color, strokeWidth, dash, gap),
      child: Container(
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: child,
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.strokeWidth, this.dash, this.gap);

  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final inset = strokeWidth / 2;
    final circle = Path()
      ..addOval(
        Rect.fromLTWH(
          inset,
          inset,
          size.width - strokeWidth,
          size.height - strokeWidth,
        ),
      );
    for (final metric in circle.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}
