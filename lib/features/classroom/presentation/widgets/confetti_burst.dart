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
