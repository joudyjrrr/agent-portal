import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';

class AppPaginationBar extends StatelessWidget {
  const AppPaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final canGoBack = currentPage > 1;
    final canGoForward = currentPage < lastPage;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _SmallPagerButton(
            icon: Icons.arrow_back_rounded,
            enabled: canGoBack,
            onTap: onPrevious,
          ),
          SizedBox(width: 8.w),
          _SmallPagerButton(
            icon: Icons.arrow_forward_rounded,
            enabled: canGoForward,
            onTap: onNext,
          ),
          SizedBox(width: 8.w),
          Text(
            'of $lastPage',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 42.w,
            height: 28.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.navyDark,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.4)),
            ),
            child: Text(
              '$currentPage',
              style: TextStyle(color: AppColors.white, fontSize: 12.sp),
            ),
          ),
          const Spacer(),
          Text(
            '$perPage',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 6.w),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.white.withValues(alpha: 0.65),
            size: 18.sp,
          ),
        ],
      ),
    );
  }
}

class _SmallPagerButton extends StatelessWidget {
  const _SmallPagerButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(
            color: const Color(0xFF243B7A).withValues(alpha: enabled ? 1 : 0.7),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            color: AppColors.white.withValues(alpha: enabled ? 1 : 0.55),
            size: 18.sp,
          ),
        ),
      ),
    );
  }
}

class FixedPaginationFooter extends StatelessWidget {
  const FixedPaginationFooter({
    super.key,
    required this.pagination,
  });

  final Widget pagination;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 12.h),
        child: pagination,
      ),
    );
  }
}
