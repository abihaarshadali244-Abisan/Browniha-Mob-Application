import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// browniha colour set: cocoa, caramel and cream.
class Palette {
  static const Color ink = Color(0xFF0B0603);
  static const Color cocoa = Color(0xFF170C07);
  static const Color chocolate = Color(0xFF2B180F);
  static const Color card = Color(0xFF1B100A);
  static const Color caramel = Color(0xFFC98F52);
  static const Color gold = Color(0xFFEBC197);
  static const Color cream = Color(0xFFF7EDDF);
  static const Color muted = Color(0xFF9C8776);
  static const Color danger = Color(0xFFFF9C7C);
  static const Color success = Color(0xFF8FCB9B);
}

/// Serif display text, used for headings and the wordmark.
TextStyle displayStyle({
  double size = 32,
  FontWeight weight = FontWeight.w600,
  Color color = Palette.cream,
  double height = 1.08,
  double letterSpacing = -0.3,
}) {
  return GoogleFonts.cormorantGaramond(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Clean sans text, used for labels, fields and body copy.
TextStyle bodyStyle({
  double size = 14,
  FontWeight weight = FontWeight.w400,
  Color color = Palette.muted,
  double height = 1.5,
  double letterSpacing = 0,
}) {
  return GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

TextStyle wordmarkStyle({double size = 26}) {
  return GoogleFonts.cormorantGaramond(
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: Palette.cream,
    letterSpacing: 1.6,
    height: 1.0,
  );
}

ThemeData buildBrownihaTheme() {
  final ThemeData base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: GoogleFonts.inter().fontFamily,
  );

  return base.copyWith(
    scaffoldBackgroundColor: Palette.ink,
    colorScheme: base.colorScheme.copyWith(
      primary: Palette.caramel,
      secondary: Palette.gold,
      surface: Palette.card,
      error: Palette.danger,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Palette.gold,
      selectionColor: Palette.caramel.withOpacity(0.35),
      selectionHandleColor: Palette.caramel,
    ),
    splashFactory: InkRipple.splashFactory,
  );
}
