import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/financial_transaction.dart';

const Color _amountNumberColor = Color(0xFFE0F2FE);
const Color _amountCurrencyColor = Color(0xFF7DD3FC);

class TransactionCard extends StatelessWidget {
  const TransactionCard({super.key, required this.transaction});

  final FinancialTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final type = transaction.transactionType;

    return Container(
      padding: EdgeInsets.all(12.w),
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
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: type.badgeBackground.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: type.badgeBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      type.icon,
                      color: type.badgeText,
                      size: 14.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      type.label,
                      style: TextStyle(
                        color: type.badgeText,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Align(
            alignment: Alignment.centerLeft,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    transaction.amount,
                    style: TextStyle(
                      color: _amountNumberColor,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'USD',
                    style: TextStyle(
                      color: _amountCurrencyColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.white.withValues(alpha: 0.08),
          ),
          SizedBox(height: 10.h),
          _DetailLine(
            label: AppStrings.fromAccountLabel,
            value: transaction.fromAccount,
          ),
          SizedBox(height: 6.h),
          _DetailLine(
            label: AppStrings.toAccountLabel,
            value: transaction.toAccount,
          ),
          SizedBox(height: 6.h),
          _DetailLine(
            label: AppStrings.dateLabel,
            value: transaction.displayDate,
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '• ',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 11.sp,
          ),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                color: AppColors.white,
                fontSize: 10.5.sp,
                height: 1.4,
              ),
              children: [
                TextSpan(text: '$label: '),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
