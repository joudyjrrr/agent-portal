import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.navy,
        onPrimary: AppColors.white,
        secondary: AppColors.navy,
        onSecondary: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.navyDark,
        background: AppColors.navyDark,
        onBackground: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.navyDark,
    );
  }
}
