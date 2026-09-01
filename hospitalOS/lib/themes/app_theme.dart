import 'package:flutter/material.dart';
import 'hospital_theme.dart';

class AppColors {
  static const Color background = Color(0xFF222327);
  static const Color sidebar = Color(0xFF1B1C20);

  static const Color primary = Color(0xFF345F58);
  static const Color secondary = Color(0xFF233132);

  static const Color card = Color(0xFF2B2D32);
  static const Color accent = Color(0xFF4A4A56);

  static const Color textPrimary = Color(0xFFF4F4F4);
  static const Color textSecondary = Color(0xFFB8B8B8);

  static const Color success = Color(0xFF3BA55C);
  static const Color warning = Color(0xFFD6A23C);
  static const Color danger = Color(0xFFC94F4F);
}

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,

    colorScheme: ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.card,
    ),

    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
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