import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color _seafoam = Color(0xFF0D9488);
  static const Color _deepTeal = Color(0xFF0F172A);
  static const Color _mist = Color(0xFFF4F8F8);
  static const Color _sand = Color(0xFFFFF7ED);

  static ThemeData lightTheme() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _seafoam,
          brightness: Brightness.light,
        ).copyWith(
          primary: _seafoam,
          secondary: const Color(0xFFFF8A4C),
          surface: Colors.white,
          surfaceContainerHighest: const Color(0xFFE6F4F1),
          onSurface: _deepTeal,
          onPrimary: Colors.white,
          outline: const Color(0xFFB7C9C7),
        );

    final baseTextTheme = GoogleFonts.manropeTextTheme();
    final textTheme = baseTextTheme.copyWith(
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: _deepTeal,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: _deepTeal,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: _deepTeal,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: _deepTeal,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        color: _deepTeal,
        height: 1.5,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: _deepTeal.withValues(alpha: 0.85),
        height: 1.45,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: _mist,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: _deepTeal,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.25)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _deepTeal,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      ),
      chipTheme: ChipThemeData(
        selectedColor: colorScheme.primary.withValues(alpha: 0.14),
        secondarySelectedColor: colorScheme.primary.withValues(alpha: 0.14),
        backgroundColor: _sand,
        labelStyle: textTheme.bodyMedium ?? const TextStyle(),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
