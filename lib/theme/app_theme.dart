// ─── העיצוב של כל האפליקציה ──────────────────────────────────────────────────
// כל הצבעים, הרווחים והגדלים במקום אחד. שינוי כאן משנה את כל המסכים.

import 'package:flutter/material.dart';

// הצבעים. הירוק מסמן תמיד משהו שנבחר או סומן.
class AppColors {
  static const background = Color(0xFF121212);
  static const surface = Color(0xFF181818);
  static const surfaceHigh = Color(0xFF282828);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB3B3B3);
  static const accent = Color(0xFF1DB954);
  static const error = Color(0xFFE24B4A);
}

/// סולם הרווחים. כל רווח באפליקציה הוא אחד מאלה.
class AppSpacing {
  static const xxs = 2.0; // בין מסגרת הכרטיס לפוסטר
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

class AppRadius {
  static const card = 8.0;
  static const poster =
      card - AppSpacing.xxs; // הפינה הפנימית ממשיכה את החיצונית
  static const pill = 24.0; // שדה החיפוש
}

class AppSizes {
  static const iconSm = 18.0; // כפתורים של עונה ופרק
  static const iconMd = 22.0; // כפתורים על הפוסטר
  static const iconLg = 32.0; // הלב שמתחת לפוסטר
  static const textSmall = 12.0;
  static const minTap =
      48.0; // באנדרואיד כל כפתור סמל תופס לפחות את הרוחב הזה
}

final appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Rubik',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.accent,
    secondary: AppColors
        .accent, // צבע הכפתורים שנבחרו. בלעדיו הוא טורקיז
    surface: AppColors.background,
    error: AppColors.error,
  ),
  // בלי שלוש ההגדרות האלה הפס העליון מקבל גוון ירוק בזמן גלילה.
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
