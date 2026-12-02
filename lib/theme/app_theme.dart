import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF121212);
  static const surface = Color(0xFF181818);
  static const surfaceHigh = Color(0xFF282828);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB3B3B3);
  static const accent = Color(0xFF1DB954);
  static const error = Color(0xFFE24B4A);
}

/// Spacing scale. Every gap and padding in the app is one of these.
class AppSpacing {
  static const xxs = 2.0; // card border to poster
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

class AppRadius {
  static const card = 8.0;
  static const poster =
      card - AppSpacing.xxs; // inner corner follows the outer one
  static const pill = 24.0; // search field
}

class AppSizes {
  static const iconSm = 18.0; // season / episode buttons
  static const iconMd = 22.0; // buttons on the poster
  static const iconLg = 32.0; // heart under the poster
  static const textSmall = 12.0;
  static const minTap =
      48.0; // Android makes every IconButton at least this wide
}

final appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Rubik',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.accent,
    secondary: AppColors
        .accent, // selected chips and Movies | Series (default is teal)
    surface: AppColors.background,
    error: AppColors.error,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.surface,
    selectedItemColor: AppColors.accent,
    unselectedItemColor: AppColors.textSecondary,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surfaceHigh,
    hintStyle: const TextStyle(color: AppColors.textSecondary),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: BorderSide.none,
    ),
  ),
);
