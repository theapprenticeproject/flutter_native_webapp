import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/core/theme/app_theme.dart';

/// The Figma Foundation text styles are the app's text theme, so a plain
/// `Text` and `Theme.of(context).textTheme` give the Figma look.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // google_fonts needs it
  final t = AppTheme.themeData.textTheme;

  void expectStyle(String name, dynamic s, double size, double line, int w) {
    expect(s.fontSize, size, reason: '$name size');
    expect(s.height, line / size, reason: '$name line height');
    expect(s.fontWeight.value, w, reason: '$name weight');
  }

  test('Title is headlineSmall: 24 / 32, bold', () {
    expectStyle('title', t.headlineSmall!, 24, 32, 700);
  });
  test('Heading is titleLarge: 18 / 24, semi bold', () {
    expectStyle('heading', t.titleLarge!, 18, 24, 600);
  });
  test('Body Large is bodyLarge: 16 / 24, regular', () {
    expectStyle('bodyLarge', t.bodyLarge!, 16, 24, 400);
  });
  test('Body is bodyMedium, the default of a plain Text: 14 / 20, regular', () {
    expectStyle('body', t.bodyMedium!, 14, 20, 400);
  });
  test('Label is labelLarge: 14 / 18, medium', () {
    expectStyle('label', t.labelLarge!, 14, 18, 500);
  });
  test('Caption is bodySmall: 12 / 16, regular', () {
    expectStyle('caption', t.bodySmall!, 12, 16, 400);
  });
}
