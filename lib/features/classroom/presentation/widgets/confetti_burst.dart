import 'dart:math';

import 'package:flutter/material.dart';

/// One confetti piece, in the 343 x 143 area of the Figma "Celebration" card.
class ConfettiPiece {
  const ConfettiPiece(this.x, this.y, this.w, this.h, {this.round = false});

  final double x, y, w, h;
  final bool round;
}

/// The 12 pieces of the Figma card (circles and rounded rectangles).
const confettiPieces = [
  ConfettiPiece(21.4, 14.3, 5.7, 5.7, round: true),
  ConfettiPiece(57.2, 42.9, 8.7, 10.8),
  ConfettiPiece(100.0, 10.0, 7.5, 10.9),
  ConfettiPiece(285.8, 17.1, 8.1, 8.1, round: true),
  ConfettiPiece(314.4, 50.0, 8.7, 10.8),
  ConfettiPiece(257.3, 64.3, 6.7, 10.8),
  ConfettiPiece(42.9, 92.9, 7.8, 7.8, round: true),
  ConfettiPiece(300.1, 107.2, 6.0, 10.6),
  ConfettiPiece(78.6, 121.5, 8.1, 10.9),
  ConfettiPiece(271.5, 128.6, 8.1, 8.1, round: true),
  ConfettiPiece(142.9, 28.6, 10.1, 10.1),
  ConfettiPiece(214.4, 21.4, 7.5, 10.9),
];

const _colors = [
  Color(0xFF5B5BD6), // accent
  Color(0xFFE8A13B), // warn
  Color(0xFF2FA866), // success
  Color(0xFFD64B4B), // danger
  Color(0xFFF2C230), // highlight
];

/// Confetti that falls in once, over the picture of the Celebration card (product
/// bug #17.1). It does not take taps. The Figma has the pieces as a static layer.
// shortcut: the Figma note points to a Lottie file; this is a plain fall and fade
// with the same pieces. Swap it for the Lottie if the designers want it.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_c.value);
        return Opacity(
          key: const Key('confetti-fade'),
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -24 * (1 - t)),
            child: LayoutBuilder(
              builder: (context, box) {
                final k = box.maxWidth / 343;
                return Stack(
                  children: [
                    for (var i = 0; i < confettiPieces.length; i++)
                      Positioned(
                        left: confettiPieces[i].x * k,
                        top: confettiPieces[i].y * k,
                        width: confettiPieces[i].w * k,
                        height: confettiPieces[i].h * k,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _colors[i % _colors.length],
                            shape: confettiPieces[i].round
                                ? BoxShape.circle
                                : BoxShape.rectangle,
                            borderRadius: confettiPieces[i].round
                                ? null
                                : BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

/// One piece of the shower: where it starts (0 to 1 of the width), when it
/// starts and how far it spins.
class _Piece {
  const _Piece(
    this.x,
    this.delay,
    this.size,
    this.color,
    this.round,
    this.spin,
  );
  final double x, delay, size, spin;
  final Color color;
  final bool round;
}

final _shower = () {
  final r = Random(8); // the same fall every time
  return [
    for (var i = 0; i < 44; i++)
      _Piece(
        r.nextDouble(),
        r.nextDouble() * 0.35,
        6 + r.nextDouble() * 6,
        _colors[r.nextInt(_colors.length)],
        r.nextBool(),
        (r.nextDouble() - 0.5) * 8,
      ),
  ];
}();

/// A confetti shower over the whole screen that ends a step (product team,
/// 8 Dec, issue 16): it falls for 3 seconds and is gone. It does not take taps,
/// and with "reduce motion" on it does nothing.
// shortcut: 44 plain pieces drawn by a painter, no Lottie. Swap it if the
// designers send a file.
class ConfettiShower extends StatefulWidget {
  const ConfettiShower({super.key});

  static const duration = Duration(seconds: 3);

  @override
  State<ConfettiShower> createState() => _ConfettiShowerState();
}

class _ConfettiShowerState extends State<ConfettiShower>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: ConfettiShower.duration)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed && mounted) setState(() {});
        })
        ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c.isCompleted || MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const Key('confetti-shower'),
          size: Size.infinite,
          painter: _ShowerPainter(_c),
        ),
      ),
    );
  }
}

class _ShowerPainter extends CustomPainter {
  _ShowerPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in _shower) {
      final f = ((t.value - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (f == 0) continue;
      final y = -20 + (size.height + 40) * Curves.easeIn.transform(f);
      final x = p.x * size.width + sin(f * 6 + p.spin) * 14;
      paint.color = p.color.withValues(alpha: f > 0.8 ? (1 - f) * 5 : 1);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(f * p.spin);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 0.7,
              height: p.size * 1.2,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ShowerPainter old) => false; // repaints on the animation
}
