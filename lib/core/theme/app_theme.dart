import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF0B7A5E);
  static const ink = Color(0xFF14231F);
  static const muted = Color(0xFF66756F);
  static const surface = Color(0xFFF3F7F5);
  static const outline = Color(0xFFDDE6E2);
  static const pickup = primary;
  static const destination = Color(0xFFE4572E);
  static const warning = Color(0xFF8A3B12);
  static const warningSurface = Color(0xFFFFF1E6);
}

abstract final class AppTheme {
  static final light = ThemeData(
    fontFamily: 'Tajawal',
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      outlineVariant: AppColors.outline,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
