import 'package:flutter/material.dart';

/// Colores compartidos definidos en `docs/design/DESIGN_SYSTEM.md`.
abstract final class AppColors {
  static const primary = Color(0xFF002852);
  static const primaryContainer = Color(0xFF103B73);
  static const secondary = Color(0xFF006A61);
  static const secondaryContainer = Color(0xFFD2F5F0);
  static const tertiary = Color(0xFF421800);
  static const tertiaryContainer = Color(0xFFFFDCCB);
  static const surface = Color(0xFFF9F9FE);
  static const surfaceContainer = Color(0xFFEEEFF3);
  static const surfaceBright = Color(0xFFFFFFFF);
  static const outline = Color(0xFF737781);
  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFB45309);
  static const error = Color(0xFFBA1A1A);
}

ThemeData buildTheme() {
  final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.primary)
      .copyWith(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.surfaceBright,
        secondary: AppColors.secondary,
        secondaryContainer: AppColors.secondaryContainer,
        tertiary: AppColors.tertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.tertiary,
        surface: AppColors.surface,
        surfaceContainer: AppColors.surfaceContainer,
        surfaceBright: AppColors.surfaceBright,
        outline: AppColors.outline,
        error: AppColors.error,
      );

  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.surface,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceBright,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.surfaceContainer),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    useMaterial3: true,
  );
}
