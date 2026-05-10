import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.primaryBlack,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkCharcoal,
      elevation: 0,
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkCharcoal,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      shadowColor: AppColors.shadowColor,
    ),
    iconTheme: const IconThemeData(color: AppColors.neonOrange),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.metallic,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.mediumGrey, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkGrey, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.neonOrange, width: 2),
      ),
      hintStyle: AppTextStyles.bodyMedium,
      labelStyle: AppTextStyles.label,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.neonOrange,
        foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyles.buttonLarge,
        elevation: 8,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.neonOrange,
        textStyle: AppTextStyles.buttonMedium,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.neonOrange,
        side: const BorderSide(color: AppColors.neonOrange, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyles.buttonLarge,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkCharcoal,
      elevation: 16,
      selectedItemColor: AppColors.neonOrange,
      unselectedItemColor: AppColors.mediumGrey,
      selectedLabelStyle: AppTextStyles.label,
      unselectedLabelStyle: AppTextStyles.caption,
      type: BottomNavigationBarType.fixed,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.neonOrange,
      foregroundColor: AppColors.white,
      elevation: 12,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkCharcoal,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 16,
    ),
    colorScheme: const ColorScheme.dark(
      primary: AppColors.neonOrange,
      primaryContainer: AppColors.brightOrange,
      secondary: AppColors.neonPink,
      secondaryContainer: AppColors.neonPurple,
      surface: AppColors.darkCharcoal,
      error: AppColors.errorRed,
      outline: AppColors.darkGrey,
    ),
  );
}
