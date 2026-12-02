import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/shared/widgets/app_tonal_button.dart';

/// Figma "Secondary Button/mobile-48": Label Large (16 / 24, medium), 48 high,
/// radius 12, light purple (#E8E8FB) with dark purple text (#3E3EA8). QA (slide
/// 10): "I'll do it later →" is a button in the design (S-01), not a text link.
void main() {
  Future<void> pump(WidgetTester tester, {double? radius}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: radius == null
                ? AppTonalButton(
                    label: "I'll do it later",
                    trailing: Icons.arrow_forward_rounded,
                    onPressed: () {},
                  )
                : AppTonalButton(
                    label: "I'll do it later",
                    radius: radius,
                    onPressed: () {},
                  ),
          ),
        ),
      ),
    );
  }

  testWidgets('Figma size and label, with an arrow', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppTonalButton(
              label: "I'll do it later",
              trailing: Icons.arrow_forward_rounded,
              onPressed: () => taps++,
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(FilledButton)).height, 48);
    final style = tester.widget<Text>(find.text("I'll do it later")).style!;
    expect(style.fontSize, 16);
    expect(style.height, 24 / 16);
    expect(style.fontWeight, FontWeight.w500);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    await tester.tap(find.text("I'll do it later"));
    expect(taps, 1);
  });

  testWidgets('radius 12, light purple, dark purple text', (tester) async {
    await pump(tester);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final shape = button.style!.shape!.resolve({}) as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(12));
    expect(button.style!.backgroundColor!.resolve({}), const Color(0xFFE8E8FB));
    expect(button.style!.foregroundColor!.resolve({}), const Color(0xFF3E3EA8));
  });

  testWidgets('a screen can ask for another radius (the Ask TAP button)', (
    tester,
  ) async {
    await pump(tester, radius: 20);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final shape = button.style!.shape!.resolve({}) as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(20));
  });
}
