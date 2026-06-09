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
