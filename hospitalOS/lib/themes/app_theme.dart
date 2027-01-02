import 'package:flutter/material.dart';
import 'hospital_theme.dart';

class AppColors {
  static const Color background = Color(0xFF0B0E13);
  static const Color sidebar = Color(0xFF10141B);

  static const Color primary = Color(0xFFD4AF37); // Champagne Gold
  static const Color secondary = Color(0xFF5CA4A9); // Platinum Teal

  static const Color card = Color(0xFF161B24);
  static const Color surface = Color(0xFF12161E);
  static const Color accent = Color(0xFF28303E);

  static const Color textPrimary = Color(0xFFF5F3EE);
  static const Color textSecondary = Color(0xFFA0A8B8);

  static const Color success = Color(0xFF2E9E6B);
  static const Color warning = Color(0xFFE0B84C);
  static const Color danger = Color(0xFFD15B5B);
}

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,

    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: Color(0xFF0B0E13),
      secondary: AppColors.secondary,
      onSecondary: Color(0xFF0B0E13),
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sidebar,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF252C38), width: 1),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C3545), width: 1),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: const Color(0xFF0B0E13),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: Color(0xFF6B5A28)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Color(0xFF0B0E13),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.card,
      selectedColor: AppColors.primary.withValues(alpha: 0.25),
      side: const BorderSide(color: Color(0xFF2A3241)),
      labelStyle: const TextStyle(color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF10141B),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2A3241)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2A3241)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),

    dividerTheme: const DividerThemeData(
      color: Color(0xFF252C38),
      thickness: 1,
    ),
  );
}

class ThemePresets {

  static const luxuryMedical = HospitalTheme(
    background: Color(0xFF121417),
    surface: Color(0xFF1C1F24),
    card: Color(0xFF252A31),
    primary: Color(0xFF4EA8DE),
    secondary: Color(0xFFD4AF37),
    text: Color(0xFFF8F9FA),
    mutedText: Color(0xFFA5A9B4),
  );

  static const royalBlue = HospitalTheme(
    background: Color(0xFF0B132B),
    surface: Color(0xFF1C2541),
    card: Color(0xFF3A506B),
    primary: Color(0xFF4EA8DE),
    secondary: Color(0xFFD4AF37),
    text: Color(0xFFF8F9FA),
    mutedText: Color(0xFFA5A9B4),
  );

  static const emeraldCare = HospitalTheme(
    background: Color(0xFF101917),
    surface: Color(0xFF172420),
    card: Color(0xFF20312B),
    primary: Color(0xFF4CAF50),
    secondary: Color(0xFFE0B84C),
    text: Color(0xFFF8F9FA),
    mutedText: Color(0xFFA5A9B4),
  );
}