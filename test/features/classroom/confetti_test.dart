import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/presentation/widgets/confetti_burst.dart';

/// Figma "KEEP Celebration" has 12 confetti pieces, circles and rounded
/// rectangles, in the top 143 of the 343 wide card. Product bug #17.1.
void main() {
  test('the Figma has 12 pieces', () {
    expect(confettiPieces, hasLength(12));
    expect(confettiPieces.where((p) => p.round), hasLength(4)); // circles
  });

  testWidgets('it starts invisible, falls in, and stays', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: SizedBox(width: 343, child: ConfettiBurst())),
      ),
    );
    double opacity() =>
        tester.widget<Opacity>(find.byKey(const Key('confetti-fade'))).opacity;
    expect(opacity(), 0);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(opacity(), 1);
  });

  testWidgets('it does not catch taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 343,
            height: 143,
            child: Stack(
              children: [
                GestureDetector(onTap: () => taps++),
                const ConfettiBurst(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(400, 300));
    expect(taps, 1);
  });
}
