import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppAssets {
  static const String backgroundWallpaper = 'assets/background/bd.jpg';
  static const String sampleCardFace = 'assets/cards/sample_front_01.jpg';
}

/// Height of the bottom deck strip. Smaller leaves more vertical space for the main card.
const double kDeckStripHeight = 300.0;

class AppThemeConfig {
  static const Color seedColor = Color(0xFFC78A62);
  static const Color scaffoldBg = Color(0xFF0B0A0D);
  static const Color appBarBg = Color(0xCC121116);
  static const Color primaryText = Color(0xFFF4EAE1);
  static const Color secondaryText = Color(0xFFC8B5A8);
  static const Color cardTop = Color(0xFF1A151B);
  static const Color cardBottom = Color(0xFF0E0C11);

  static ThemeData theme() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      useMaterial3: true,
    );
    return ThemeData(
      colorScheme: base.colorScheme,
      scaffoldBackgroundColor: base.scaffoldBackgroundColor,
      useMaterial3: base.useMaterial3,
      textTheme: GoogleFonts.notoSansThaiTextTheme(base.textTheme),
      primaryTextTheme: GoogleFonts.notoSansThaiTextTheme(
        base.primaryTextTheme,
      ),
    );
  }
}
