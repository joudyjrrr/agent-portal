import 'package:flutter/material.dart';

import 'app_colors.dart';

const appCardGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF0C1531),
    Color(0xFF0F1936),
    Color(0xFF0A0F24),
  ],
);

const appProfileGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.navy, AppColors.navyDark],
);

const appProfileTileGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF12244A), Color(0xFF081428)],
);

const appProfileBorderColor = Color(0x1AFFFFFF);

BoxDecoration appCardDecoration({
  BorderRadius? borderRadius,
  Border? border,
}) =>
    BoxDecoration(
      gradient: appCardGradient,
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      border:
          border ?? Border.all(color: AppColors.white.withValues(alpha: 0.08)),
    );

BoxDecoration appProfileDialogDecoration({
  BorderRadius? borderRadius,
}) =>
    BoxDecoration(
      gradient: appProfileGradient,
      borderRadius: borderRadius ?? BorderRadius.circular(20),
      border: Border.all(color: appProfileBorderColor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.45),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ],
    );

BoxDecoration appProfileTileDecoration({
  BorderRadius? borderRadius,
}) =>
    BoxDecoration(
      gradient: appProfileTileGradient,
      borderRadius: borderRadius ?? BorderRadius.circular(12),
      border: Border.all(color: AppColors.white.withValues(alpha: 0.05)),
    );
