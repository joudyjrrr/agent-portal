import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/timeline_item.dart';

const Color _greenBadgeBg = Color(0xFF0B343F);
const Color _greenAccent = Color(0xFF4ADE80);
const Color _redBadgeBg = Color(0xFF3F1418);
const Color _redAccent = Color(0xFFFCA5A5);
const Color _referralBadgeBg = Color(0xFF094867);
const Color _referralAccent = Color(0xFF7DD3FC);

class TimelineCard extends StatelessWidget {
  const TimelineCard({super.key, required this.item});

  final TimelineItem item;

  @override
  Widget build(BuildContext context) {
    final isEntry = item.type == TimelineEntryType.entry;
    final typeColor = isEntry ? _greenAccent : _redAccent;
    final sourceColors = _sourceColors(item.source, isEntry);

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
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      item.displayDate,
                      maxLines: 1,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.72),
                        fontSize: 9.sp,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                _TypeBadge(
                  label: item.type.label,
                  color: typeColor,
                  backgroundColor: isEntry ? _greenBadgeBg : _redBadgeBg,
                  isEntry: isEntry,
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                _SourceBadge(
                  label: item.source.label,
                  backgroundColor: sourceColors.background,
                  textColor: sourceColors.text,
                ),
                const Spacer(),
                Text(
                  AppStrings.sourceLabel,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.45),
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.centerRight,
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.45),
                    fontSize: 10.sp,
                    height: 1.3,
                  ),
                  children: [
                    TextSpan(text: '${AppStrings.accountLabel} : '),
                    TextSpan(
                      text: item.login,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceColors {
  const _SourceColors({required this.background, required this.text});

  final Color background;
  final Color text;
}

_SourceColors _sourceColors(TimelineSource source, bool isEntry) {
  return switch (source) {
    TimelineSource.transfer => _SourceColors(
        background: isEntry ? _greenBadgeBg : _redBadgeBg,
        text: isEntry ? _greenAccent : _redAccent,
      ),
    TimelineSource.initial || TimelineSource.secondary => const _SourceColors(
        background: _referralBadgeBg,
        text: _referralAccent,
      ),
  };
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({
    required this.label,
    required this.color,
    required this.isEntry,
    this.backgroundColor,
  });

  final String label;
  final Color color;
  final bool isEntry;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isEntry ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
            color: color,
            size: 10.sp,
          ),
          SizedBox(width: 3.w),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
