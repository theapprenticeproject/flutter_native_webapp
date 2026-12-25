import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_theme.dart';

/// The text styles of the Figma Foundation page ("Mobile/..."). Use these, not a
/// size and a weight of your own: the designer's note was that we used the same
/// bold everywhere. Only Title is bold (700); Heading is 600, Label 500, and the
/// body and caption texts are regular (400).
class AppText {
  const AppText._();

  static TextStyle _inter(
    double size,
    double line,
    FontWeight weight,
    Color c,
  ) => GoogleFonts.inter(
    fontSize: size,
    height: line / size,
    fontWeight: weight,
    color: c,
    letterSpacing: 0,
  );

  /// 24 / 32, bold.
  static TextStyle title({Color color = AppTheme.textColor}) =>
      _inter(24, 32, FontWeight.w700, color);

  /// 18 / 24, semi bold.
  static TextStyle heading({Color color = AppTheme.textColor}) =>
      _inter(18, 24, FontWeight.w600, color);

  /// 16 / 24, regular. Chat messages.
  static TextStyle bodyLarge({Color color = AppTheme.textColor}) =>
      _inter(16, 24, FontWeight.w400, color);

  /// 14 / 20, regular.
  static TextStyle body({Color color = AppTheme.textColor}) =>
      _inter(14, 20, FontWeight.w400, color);

  /// 16 / 24, medium. Secondary buttons.
  static TextStyle labelLarge({Color color = AppTheme.textColor}) =>
      _inter(16, 24, FontWeight.w500, color);

  /// 14 / 18, medium. Chips and small labels.
  static TextStyle label({Color color = AppTheme.textColor}) =>
      _inter(14, 18, FontWeight.w500, color);

  /// 12 / 16, regular.
  static TextStyle caption({Color color = AppTheme.textColor}) =>
      _inter(12, 16, FontWeight.w400, color);

  /// The Figma styles in the Material slots, so a plain `Text` (bodyMedium) and
  /// `Theme.of(context).textTheme` give the Figma look.
  static TextTheme textTheme() => TextTheme(
    headlineSmall: title(), // Title
    titleLarge: heading(), // Heading
    bodyLarge: bodyLarge(), // Body Large
    bodyMedium: body(), // Body, the default of a plain Text
    titleMedium: labelLarge(), // Label Large
    labelLarge: label(), // Label
    bodySmall: caption(), // Caption
  );
}
