import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/agent_notification.dart';

const _rejectionAccent = Color(0xFFE879A9);
const _rejectionBorder = Color(0x66E879A9);

Future<void> showRejectedAgencySheet(
  BuildContext context,
  AgentNotification notification,
) {
  final reason = notification.rejectionReason ?? '—';

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1A1030), Color(0xFF0D0820)],
            ),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: _rejectionBorder),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56.r,
                      height: 56.r,
                      decoration: BoxDecoration(
                        color: _rejectionAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: _rejectionAccent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Icon(
                        Icons.error_outline_rounded,
                        color: _rejectionAccent,
                        size: 30.r,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      AppStrings.exclusiveRejectionHeader,
                      style: TextStyle(
                        color: _rejectionAccent,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      notification.titleText,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 18.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 18.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        reason,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 15.sp,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                top: 10.h,
                end: 10.w,
                child: _CloseButton(onTap: () => Navigator.of(context).pop()),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showAcceptedAgencySheet(
  BuildContext context, {
  required String agentName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final bottomInset = MediaQuery.paddingOf(context).bottom;

      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.navy, AppColors.navyDark],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, bottomInset + 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: AppColors.navyDark,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Icon(
                          Icons.workspace_premium_outlined,
                          color: AppColors.gold,
                          size: 24.r,
                        ),
                      ),
                      const Spacer(),
                      _CloseButton(
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    AppStrings.exclusiveAcceptedTitle,
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppStrings.startExclusiveJourney,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.navyDark,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppStrings.congratulationsTitle(agentName),
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          AppStrings.acceptedBody1,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.9),
                            fontSize: 14.sp,
                            height: 1.7,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          AppStrings.acceptedBody2,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.9),
                            fontSize: 14.sp,
                            height: 1.7,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          AppStrings.acceptedBody3,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.9),
                            fontSize: 14.sp,
                            height: 1.7,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Text(
                          AppStrings.acceptedBody4,
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 14.sp,
                            height: 1.7,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.15),
            ),
          ),
          child: Icon(
            Icons.close_rounded,
            color: AppColors.white.withValues(alpha: 0.8),
            size: 20.r,
          ),
        ),
      ),
    );
  }
}
