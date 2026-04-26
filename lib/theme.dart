import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class AppColors {
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF14141C);
  static const Color surfaceAlt = Color(0xFF1C1C28);
  static const Color sidebar = Color(0xFF0F0F16);
  static const Color player = Color(0xFF111119);

  static const Color primary = Color(0xFFA855F7);
  static const Color primaryDeep = Color(0xFF7C3AED);
  static const Color primarySoft = Color(0xFFC084FC);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B4C2);
  static const Color textMuted = Color(0xFF6B6B7A);

  static const Color divider = Color(0xFF26263A);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF6D28D9), Color(0xFF9333EA), Color(0xFF7C3AED)],
  );

  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0A0F), Color(0xFF15101F)],
  );
}
ThemeData buildAppTheme() {
  const base = ColorScheme.dark(
    primary: AppColors.primary,
    secondary: AppColors.primarySoft,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
  );

  final baseTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: base,
    scaffoldBackgroundColor: AppColors.background,
    iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 20),
    dividerColor: AppColors.divider,
  );

  return baseTheme.copyWith(
    textTheme: GoogleFonts.outfitTextTheme(baseTheme.textTheme).copyWith(
      displayLarge: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
      ),
      headlineLarge: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
        fontSize: 56,
        letterSpacing: -1.5,
      ),
      headlineMedium: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 28,
        letterSpacing: -0.5,
      ),
      titleLarge: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 22,
      ),
      titleMedium: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
      bodyMedium: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      bodySmall: const TextStyle(color: AppColors.textMuted, fontSize: 12),
      labelLarge: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
