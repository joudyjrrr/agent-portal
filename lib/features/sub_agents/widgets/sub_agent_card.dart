import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/sub_agent_item.dart';

const Color _tileBgDark = Color(0xFF0A0E1B);
const Color _balanceAccent = Color(0xFF38BDF8);
const Color _accountsAccent = Color(0xFFA78BFA);
const Color _clientsAccent = Color(0xFFFBBF24);
const Color _commissionAccent = Color(0xFF22C55E);
const Color _commissionValue = Color(0xFF4ADE80);
const Color _transferAccent = Color(0xFF38BDF8);
const Color _labelColor = Color(0xFFB0B8C8);
const Color _verifiedColor = Color(0xFF86EFAC);
const Color _verifiedBg = Color(0x1A22C55E);
const Color _unverifiedColor = Color(0xFFFCA5A5);
const Color _unverifiedBg = Color(0x1AEF4444);

class SubAgentCard extends StatelessWidget {
  const SubAgentCard({
    super.key,
    required this.agent,
    this.onTap,
  });

  final SubAgentItem agent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.navyDark,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Badge(
                label: agent.isVerified
                    ? AppStrings.verifiedBadge
                    : AppStrings.unverifiedBadge,
                color: agent.isVerified
                    ? _verifiedColor
                    : _unverifiedColor,
                background: agent.isVerified
                    ? _verifiedBg
                    : _unverifiedBg,
              ),
              const Spacer(),
              _Badge(
                label: agent.isReferred
                    ? AppStrings.referralBadge
                    : AppStrings.transferBadge,
                color: _transferAccent,
                background: const Color(0xFF0C1A2E),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            agent.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            agent.country,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.7),
              fontSize: 11.sp,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _MetricCell(
                  label: AppStrings.totalCommissions,
                  value: '${agent.totalCommissions} USD',
                  accent: _commissionAccent,
                  valueColor: _commissionValue,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _MetricCell(
                  label: AppStrings.totalBalance,
                  value: '${agent.totalBalance} USD',
                  accent: _balanceAccent,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: _MetricCell(
                  label: AppStrings.numberOfClients,
                  value: '${agent.subClientNumber}',
                  accent: _clientsAccent,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: _MetricCell(
                  label: AppStrings.numberOfAccounts,
                  value: '${agent.subAccountsNumber}',
                  accent: _accountsAccent,
                ),
              ),
            ],
          ),
        ],
      ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7.r),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    required this.accent,
    this.valueColor = AppColors.white,
  });

  final String label;
  final String value;
  final Color accent;
  final Color valueColor;

  Color get _bgTint => Color.lerp(_tileBgDark, accent, 0.1)!;
  Color get _borderFade => Color.lerp(_tileBgDark, accent, 0.22)!;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        constraints: BoxConstraints(minHeight: 38.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_bgTint, _tileBgDark],
            begin: AlignmentDirectional.centerEnd,
            end: AlignmentDirectional.centerStart,
          ),
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.04),
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [accent, _borderFade],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _labelColor,
                          fontSize: 11.sp,
                          height: 1.05,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            color: valueColor,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
