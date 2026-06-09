import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/commission_item.dart';

const Color _detailGreen = Color(0xFF15803D);
const Color _mutedText = Color(0xFFB0B8C8);

class CommissionCard extends StatelessWidget {
  const CommissionCard({super.key, required this.commission});

  final CommissionItem commission;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0C1531),
            Color(0xFF0F1936),
            Color(0xFF0A0F24),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                commission.profit,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'USD',
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.55),
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.white.withValues(alpha: 0.08),
          ),
          SizedBox(height: 8.h),
          _DetailRow(
            label: AppStrings.accountNumber,
            value: '${commission.sourceLogin}',
          ),
          SizedBox(height: 5.h),
          _DetailRow(
            label: AppStrings.volume,
            value: '${commission.lot} ${AppStrings.lot}',
          ),
          SizedBox(height: 5.h),
          _DetailRow(
            label: AppStrings.symbol,
            value: commission.symbol,
          ),
          SizedBox(height: 5.h),
          _DetailRow(
            label: AppStrings.time,
            value: commission.displayTime,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '+',
          style: TextStyle(
            color: _detailGreen,
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: RichText(
            textAlign: TextAlign.start,
            text: TextSpan(
              style: TextStyle(
                color: _mutedText,
                fontSize: 10.sp,
                height: 1.35,
              ),
              children: [
                TextSpan(text: '$label : '),
                TextSpan(
                  text: value,
                  style: const TextStyle(color: AppColors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
