import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // ── Spacing ──────────────────────────────────────────────────────────────
  static const double outerPadding = 16.0;
  static const double sectionSpacing = 20.0;
  static const double elementSpacing = 12.0;

  // ── Radii ─────────────────────────────────────────────────────────────────
  static const double borderRadius = 20.0;
  static const double cardRadius = 24.0;
  static const double chipRadius = 20.0;
  static const double fieldRadius = 14.0;
  static const double buttonRadius = 20.0;

  // ── Animation ─────────────────────────────────────────────────────────────
  static const Duration animDuration = Duration(milliseconds: 300);
  static const Curve animCurve = Curves.easeInOut;

  // ── Light Colors ──────────────────────────────────────────────────────────
  static const Color primaryColor = Color(0xFF6750A4);
  static const Color secondaryColor = Color(0xFF625B71);
  static const Color backgroundLight = Color(0xFFF8F7FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF1C1B1F);
  static const Color outlineLight = Color(0xFFCAC4D0);

  // ── Dark Colors ───────────────────────────────────────────────────────────
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color textDark = Color(0xFFE6E1E5);
  static const Color outlineDark = Color(0xFF49454F);

  // ── Accent / Gradient ─────────────────────────────────────────────────────
  static const Color gradientStart = Color(0xFF6750A4);
  static const Color gradientEnd = Color(0xFF4F8CFF);
  static const Color accentGreen = Color(0xFF34C759);
  static const Color accentBlue = Color(0xFF4F8CFF);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ── Shadows ───────────────────────────────────────────────────────────────
  static List<BoxShadow> cardShadowLight = [
    BoxShadow(
      color: Colors.black.withOpacity(0.07),
      blurRadius: 24,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: Colors.white.withOpacity(0.85),
      blurRadius: 12,
      offset: const Offset(-3, -3),
    ),
  ];

  static List<BoxShadow> cardShadowDark = [
    BoxShadow(
      color: Colors.black.withOpacity(0.35),
      blurRadius: 24,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: gradientStart.withOpacity(0.38),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  // ── Light Theme ───────────────────────────────────────────────────────────
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.light(
          primary: primaryColor,
          secondary: secondaryColor,
          surface: surfaceLight,
          background: backgroundLight,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: textLight,
          onBackground: textLight,
          outline: outlineLight,
        ),
        scaffoldBackgroundColor: backgroundLight,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: textLight,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
          iconTheme: IconThemeData(color: textLight),
        ),
        cardTheme: CardThemeData(
          color: surfaceLight,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(chipRadius),
          ),
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: primaryColor,
          thumbColor: primaryColor,
          inactiveTrackColor: Color(0xFFD0BCFF),
          overlayColor: Color(0x20D0BCFF),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0x08000000),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
            borderSide: const BorderSide(color: outlineLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
            borderSide: const BorderSide(color: outlineLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );

  // ── Dark Theme ────────────────────────────────────────────────────────────
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          secondary: secondaryColor,
          surface: surfaceDark,
          background: backgroundDark,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: textDark,
          onBackground: textDark,
          outline: outlineDark,
        ),
        scaffoldBackgroundColor: backgroundDark,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: textDark,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
          iconTheme: IconThemeData(color: textDark),
        ),
        cardTheme: CardThemeData(
          color: surfaceDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(chipRadius),
          ),
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: primaryColor,
          thumbColor: primaryColor,
          inactiveTrackColor: Color(0x406750A4),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0x0AFFFFFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
            borderSide: const BorderSide(color: outlineDark),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
            borderSide: const BorderSide(color: outlineDark),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );
}
