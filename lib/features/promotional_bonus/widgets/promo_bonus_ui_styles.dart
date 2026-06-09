import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';

abstract final class PromoBonusUiStyles {
  static const beneficiaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0C1D3A),
      Color(0xFF07163A),
      Color(0xFF050D26),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const addBeneficiaryBlue = Color(0xFF38BDF8);

  static BoxDecoration beneficiarySectionDecoration({double radius = 12}) {
    return BoxDecoration(
      gradient: beneficiaryGradient,
      borderRadius: BorderRadius.circular(radius.r),
      border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
    );
  }
}
