import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Values copied from the Figma "Design System" page (Table 3 in the report).
class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const primaryDark = Color(0xFF3730A3);
  static const primaryTint = Color(0xFFE0E7FF);
  static const secondary = Color(0xFF0F766E);
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF111827);
  static const textMuted = Color(0xFF4B5563);
  static const border = Color(0xFFD1D5DB);
  static const borderStrong = Color(0xFF6B7280);
  static const error = Color(0xFFB91C1C);
  static const errorBg = Color(0xFFFEE2E2);
  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);
  static const disabled = Color(0xFF6B7280);
  static const disabledBg = Color(0xFFE5E7EB);
}

/// Spacing system: multiples of 8 (4 for tight gaps).
class Gap {
  static const xs = 4.0, sm = 8.0, md = 16.0, lg = 24.0, xl = 32.0;
}

ThemeData buildTheme() {
  final base = GoogleFonts.interTextTheme();
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      error: AppColors.error,
      surface: AppColors.surface,
    ),
    textTheme: base.copyWith(
      headlineMedium: base.headlineMedium!.copyWith(fontSize: 24, height: 32 / 24, fontWeight: FontWeight.w700, color: AppColors.text),
      titleLarge: base.titleLarge!.copyWith(fontSize: 20, height: 28 / 20, fontWeight: FontWeight.w600, color: AppColors.text),
      bodyLarge: base.bodyLarge!.copyWith(fontSize: 16, height: 24 / 16, color: AppColors.text),
      bodyMedium: base.bodyMedium!.copyWith(fontSize: 16, height: 24 / 16, color: AppColors.textMuted),
      bodySmall: base.bodySmall!.copyWith(fontSize: 14, height: 20 / 14, color: AppColors.textMuted),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.text,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: GoogleFonts.inter(fontSize: 14, color: Colors.white),
      actionTextColor: Colors.white,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryTint,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => GoogleFonts.inter(
            fontSize: 14,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.textMuted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.textMuted,
          )),
    ),
  );
}
