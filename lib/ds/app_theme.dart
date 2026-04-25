import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Centralised Material theme for Piano Tap. Uses Bungee for headlines
/// (bold, geometric, music-friendly) and Inter for body copy.
class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final base = ThemeData.dark(useMaterial3: true);
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.background,
      onSurface: AppColors.text,
      tertiary: AppColors.accent,
    );

    final headline = GoogleFonts.bungee(
      color: AppColors.text,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.2,
    );
    final body = GoogleFonts.inter(
      color: AppColors.text,
      fontWeight: FontWeight.w500,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme.copyWith(
        displayLarge: headline.copyWith(fontSize: 44),
        displayMedium: headline.copyWith(fontSize: 36),
        headlineMedium: headline.copyWith(fontSize: 28),
        titleLarge: GoogleFonts.inter(
          color: AppColors.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: body.copyWith(fontSize: 16),
        bodyMedium: body.copyWith(fontSize: 14),
        bodySmall: body.copyWith(fontSize: 12, color: AppColors.accent),
        labelLarge: GoogleFonts.bungee(
          color: AppColors.text,
          fontSize: 16,
          letterSpacing: 1.4,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.text),
    );
  }
}
