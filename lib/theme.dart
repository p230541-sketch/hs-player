/// HS Player — Theme & Design System
///
/// Defines the dark music-themed color palette and typography used
/// consistently across every screen.
///
/// Color palette:
///   background  #0A0A0F  — near-black page background
///   surface     #14141C  — card / sheet background
///   primary     #8B5CF6  — purple accent (buttons, highlights)
///   primaryDeep #6D28D9  — darker purple for gradients
library;
///
/// Typography: Poppins (via google_fonts)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All color constants used in the app.
class AppColors {
  // Dark theme colors (kept for backward compatibility)
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface    = Color(0xFF14141C);
  static const Color surfaceAlt = Color(0xFF1C1C28);
  static const Color sidebar    = Color(0xFF0F0F16);
  static const Color player     = Color(0xFF111119);

  static const Color primary = Color(0xFFA855F7);
  static const Color primaryDeep = Color(0xFF7C3AED);
  static const Color primarySoft = Color(0xFFC084FC);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B4C2);
  static const Color textMuted = Color(0xFF6B6B7A);

  static const Color divider = Color(0xFF26263A);

  // Light theme colors
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color surfaceLight    = Color(0xFFFFFFFF);
  static const Color surfaceAltLight = Color(0xFFF5F5F5);
  static const Color sidebarLight    = Color(0xFFF8F8F8);
  static const Color playerLight     = Color(0xFFFFFFFF);

  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF4A4A4A);
  static const Color textMutedLight = Color(0xFF9E9E9E);

  static const Color dividerLight = Color(0xFFE0E0E0);
  
  // Theme-aware color getters
  static Color getBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? background 
        : backgroundLight;
  }
  
  static Color getSurface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? surface 
        : surfaceLight;
  }
  
  static Color getSurfaceAlt(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? surfaceAlt 
        : surfaceAltLight;
  }
  
  static Color getSidebar(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? sidebar 
        : sidebarLight;
  }
  
  static Color getPlayer(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? player 
        : playerLight;
  }
  
  static Color getTextPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? textPrimary 
        : textPrimaryLight;
  }
  
  static Color getTextSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? textSecondary 
        : textSecondaryLight;
  }
  
  static Color getTextMuted(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? textMuted 
        : textMutedLight;
  }
  
  static Color getDivider(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? divider 
        : dividerLight;
  }
  
  static LinearGradient getBgGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? bgGradient 
        : bgGradientLight;
  }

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

  static const LinearGradient bgGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFAFAFA), Color(0xFFF0F0F0)],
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

ThemeData buildLightTheme() {
  const base = ColorScheme.light(
    primary: AppColors.primary,
    secondary: AppColors.primarySoft,
    surface: AppColors.surfaceLight,
    onSurface: AppColors.textPrimaryLight,
  );

  final baseTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: base,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    iconTheme: const IconThemeData(color: AppColors.textSecondaryLight, size: 20),
    dividerColor: AppColors.dividerLight,
  );

  return baseTheme.copyWith(
    textTheme: GoogleFonts.outfitTextTheme(baseTheme.textTheme).copyWith(
      displayLarge: const TextStyle(
        color: AppColors.textPrimaryLight,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
      ),
      headlineLarge: const TextStyle(
        color: AppColors.textPrimaryLight,
        fontWeight: FontWeight.w800,
        fontSize: 56,
        letterSpacing: -1.5,
      ),
      headlineMedium: const TextStyle(
        color: AppColors.textPrimaryLight,
        fontWeight: FontWeight.w700,
        fontSize: 28,
        letterSpacing: -0.5,
      ),
      titleLarge: const TextStyle(
        color: AppColors.textPrimaryLight,
        fontWeight: FontWeight.w700,
        fontSize: 22,
      ),
      titleMedium: const TextStyle(
        color: AppColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
      bodyMedium: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 14),
      bodySmall: const TextStyle(color: AppColors.textMutedLight, fontSize: 12),
      labelLarge: const TextStyle(
        color: AppColors.textPrimaryLight,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
