import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/publishing_task.dart';
import '../models/tasks_offers_access.dart';

const Color _slate800 = Color(0xFF1E293B);
const Color _slate900 = Color(0xFF0F172A);
const Color _cyan500 = Color(0xFF06B6D4);
const Color _amber500 = Color(0xFFF59E0B);
const Color _mutedText = Color(0x8CFFFFFF);
const Color _barBg = Color(0x1FFFFFFF);
const Color _gold = Color(0xFFD4AF37);

class PublishingTaskCard extends StatefulWidget {
  const PublishingTaskCard({
    super.key,
    required this.task,
    this.access,
    this.onUpgradeToExclusive,
    this.onSubmit,
    this.onMySubmissions,
    this.onCompanyRequests,
    this.onRequestDailyPost,
    this.onIncompleteDailyShares,
    this.activeDailySharesCount = 0,
  });

  final PublishingTask task;
  final TasksOffersAccess? access;
  final VoidCallback? onUpgradeToExclusive;
  final VoidCallback? onSubmit;
  final VoidCallback? onMySubmissions;
  final VoidCallback? onCompanyRequests;
  final VoidCallback? onRequestDailyPost;
  final VoidCallback? onIncompleteDailyShares;
  final int activeDailySharesCount;

  @override
  State<PublishingTaskCard> createState() => _PublishingTaskCardState();
}

class _PublishingTaskCardState extends State<PublishingTaskCard> {
  bool _overlayVisible = false;

  @override
  void didUpdateWidget(PublishingTaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task.id != widget.task.id ||
        oldWidget.access?.agentRankId != widget.access?.agentRankId) {
      _overlayVisible = false;
    }
  }

  void _handleAction({
    required bool rankLocked,
    required bool enabled,
    VoidCallback? action,
  }) {
    if (rankLocked && !_overlayVisible) {
      setState(() => _overlayVisible = true);
      return;
    }
    if (enabled && action != null) action();
  }

  ({String label, Color color, Color background}) _periodStyle(String period) {
    return switch (period) {
      'week' => (
          label: AppStrings.weeklyPeriod,
          color: const Color(0xFFD8B4FE),
          background: const Color(0xFF581C87).withValues(alpha: 0.45),
        ),
      'day' => (
          label: AppStrings.dailyPeriod,
          color: const Color(0xFF7DD3FC),
          background: const Color(0xFF0C4A6E).withValues(alpha: 0.55),
        ),
      _ => (
          label: AppStrings.monthlyPeriod,
          color: const Color(0xFF7DD3FC),
          background: const Color(0xFF1E3A8A).withValues(alpha: 0.45),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final rules = widget.access;
    final lockOverlay = rules?.taskLockOverlay(task);
    final rankLocked = lockOverlay != null;
    final submitEnabled = rules?.submitEnabled(task) ?? task.canSubmit;
    final mySubmissionsEnabled = rules?.mySubmissionsEnabled(task) ?? true;
    final requestDailyEnabled =
        rules?.requestDailyPostEnabled(task) ?? task.canSubmit;
    final incompleteSharesEnabled =
        rules?.incompleteSharesEnabled(task) ?? true;

    final periodStyle = _periodStyle(task.period);
    final topGlow = task.canSubmit
        ? _cyan500.withValues(alpha: 0.30)
        : _amber500.withValues(alpha: 0.20);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              _slate800.withValues(alpha: 0.90),
              _slate800.withValues(alpha: 0.80),
              _slate900.withValues(alpha: 0.95),
            ],
          ),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 96.h,
              child: Opacity(
                opacity: 0.4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [topGlow, Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: rankLocked && !_overlayVisible
                  ? () => setState(() => _overlayVisible = true)
                  : null,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 14.w, 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TaskHeader(
                      task: task,
                      periodStyle: periodStyle,
                    ),
                    SizedBox(height: 12.h),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Text(
                          '${task.submittedCount} / ${task.requiredMonthly}',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          AppStrings.sentSubmissions,
                          style: TextStyle(
                            color: _mutedText,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: task.progress,
                        minHeight: 5.h,
                        backgroundColor: _barBg,
                        color: AppColors.teal,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatusChip(canSubmit: task.canSubmit),
                        _RemainingBox(remaining: task.remaining),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    if (task.isDailyPost) ...[
                      _DailyTealButton(
                        label: AppStrings.requestDailyPost,
                        enabled: requestDailyEnabled,
                        onTap: () => _handleAction(
                          rankLocked: rankLocked,
                          enabled: requestDailyEnabled,
                          action: widget.onRequestDailyPost,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Expanded(
                            child: _DailyTealButton(
                              label: AppStrings.incompleteDailyPosts(
                                widget.activeDailySharesCount,
                              ),
                              enabled: incompleteSharesEnabled,
                              onTap: () => _handleAction(
                                rankLocked: rankLocked,
                                enabled: incompleteSharesEnabled,
                                action: widget.onIncompleteDailyShares,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: _MySubmissionsButton(
                              enabled: mySubmissionsEnabled,
                              onTap: () => _handleAction(
                                rankLocked: rankLocked,
                                enabled: mySubmissionsEnabled,
                                action: widget.onMySubmissions,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (task.hasCompanyRequests)
                      Row(
                        children: [
                          Expanded(
                            child: _CompanyRequestsButton(
                              count: task.companyRequests.length,
                              enabled: mySubmissionsEnabled,
                              onTap: () => _handleAction(
                                rankLocked: rankLocked,
                                enabled: mySubmissionsEnabled,
                                action: widget.onCompanyRequests,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: _MySubmissionsButton(
                              enabled: mySubmissionsEnabled,
                              onTap: () => _handleAction(
                                rankLocked: rankLocked,
                                enabled: mySubmissionsEnabled,
                                action: widget.onMySubmissions,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _SubmitButton(
                              enabled: submitEnabled,
                              onTap: () => _handleAction(
                                rankLocked: rankLocked,
                                enabled: submitEnabled,
                                action: widget.onSubmit,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: _MySubmissionsButton(
                              enabled: mySubmissionsEnabled,
                              onTap: () => _handleAction(
                                rankLocked: rankLocked,
                                enabled: mySubmissionsEnabled,
                                action: widget.onMySubmissions,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            if (lockOverlay != null && _overlayVisible)
              Positioned.fill(
                child: switch (lockOverlay) {
                  TaskRankLockOverlay.exclusiveUpgrade =>
                    _ExclusiveUpgradeLockedOverlay(
                      onUpgrade: widget.onUpgradeToExclusive,
                    ),
                  TaskRankLockOverlay.nextRank => const _NextRankLockedOverlay(),
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskHeader extends StatelessWidget {
  const _TaskHeader({
    required this.task,
    required this.periodStyle,
  });

  final PublishingTask task;
  final ({String label, Color color, Color background}) periodStyle;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProgressRing(percent: task.progressPercent),
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 8.w,
                  end: 36.w,
                  top: 4.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.publishingTaskName(task.name),
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _PeriodBadge(
                        label: periodStyle.label,
                        color: periodStyle.color,
                        background: periodStyle.background,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        PositionedDirectional(
          top: 2.h,
          end: -28.w,
          child: task.taskPoints == null
              ? const SizedBox.shrink()
              : _XpRibbon(points: task.taskPoints!),
        ),
      ],
    );
  }
}

class _XpRibbon extends StatelessWidget {
  const _XpRibbon({required this.points});

  final int points;

  static const Color _ribbonStart = Color(0xFF122B40);
  static const Color _ribbonEnd = Color(0xFF084966);

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Transform.rotate(
      angle: isRtl ? -0.785398 : 0.785398,
      child: Container(
        width: 92.w,
        padding: EdgeInsets.symmetric(vertical: 5.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
            end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
            colors: [_ribbonStart, _ribbonEnd],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'XP ',
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.92),
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  height: 1,
                ),
              ),
              TextSpan(
                text: '$points',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final value = (percent / 100).clamp(0.0, 1.0);

    return SizedBox(
      width: 44.w,
      height: 44.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value,
            strokeWidth: 3,
            backgroundColor: _barBg,
            color: AppColors.teal,
          ),
          Text(
            '$percent%',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodBadge extends StatelessWidget {
  const _PeriodBadge({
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
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.canSubmit});

  final bool canSubmit;

  @override
  Widget build(BuildContext context) {
    final color = canSubmit
        ? const Color(0xFF4ADE80).withValues(alpha: 0.65)
        : const Color(0xFFFBBF24);
    final background = canSubmit
        ? const Color(0xFF14532D).withValues(alpha: 0.22)
        : const Color(0xFF422006).withValues(alpha: 0.45);

    return Container(
      constraints: BoxConstraints(maxWidth: 118.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withValues(alpha: canSubmit ? 0.30 : 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            canSubmit
                ? Icons.check_circle_outline_rounded
                : Icons.schedule_rounded,
            color: color,
            size: 13.sp,
          ),
          SizedBox(width: 4.w),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                canSubmit
                    ? AppStrings.canApplySubmissions
                    : AppStrings.cannotSubmitNow,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemainingBox extends StatelessWidget {
  const _RemainingBox({required this.remaining});

  final int remaining;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.remainingLabel,
            style: TextStyle(color: _mutedText, fontSize: 10.sp),
          ),
          SizedBox(width: 4.w),
          Text(
            '$remaining',
            style: TextStyle(
              color: _cyan500,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyTealButton extends StatelessWidget {
  const _DailyTealButton({
    required this.label,
    required this.enabled,
    this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = enabled
        ? const Color(0xFF0E4465).withValues(alpha: 0.55)
        : AppColors.white.withValues(alpha: 0.14);
    final background = enabled
        ? const Color(0xFF084D5E)
        : const Color(0xFF334155).withValues(alpha: 0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Ink(
          width: double.infinity,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: enabled
                    ? AppColors.white
                    : AppColors.white.withValues(alpha: 0.45),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanyRequestsButton extends StatelessWidget {
  const _CompanyRequestsButton({
    required this.count,
    required this.enabled,
    this.onTap,
  });

  final int count;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = enabled
        ? const Color(0xFF0E4465).withValues(alpha: 0.55)
        : AppColors.white.withValues(alpha: 0.14);
    final background = enabled
        ? const Color(0xFF084D5E)
        : const Color(0xFF334155).withValues(alpha: 0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    AppStrings.companyRequests(count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.45),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Icon(
                  Icons.groups_rounded,
                  color: enabled
                      ? AppColors.white
                      : AppColors.white.withValues(alpha: 0.45),
                  size: 15.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.enabled,
    this.onTap,
  });

  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = enabled
        ? const Color(0xFF0E4465).withValues(alpha: 0.55)
        : AppColors.white.withValues(alpha: 0.14);
    final background = enabled
        ? const Color(0xFF084D5E)
        : const Color(0xFF334155).withValues(alpha: 0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    AppStrings.submitTask,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.45),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Builder(
                  builder: (context) {
                    final isRtl =
                        Directionality.of(context) == TextDirection.rtl;
                    return Transform.rotate(
                      angle: isRtl ? -0.785398 : 0.785398,
                      child: Icon(
                        enabled ? Icons.send_rounded : Icons.warning_amber_rounded,
                        color: enabled
                            ? AppColors.white
                            : AppColors.white.withValues(alpha: 0.45),
                        size: 15.sp,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MySubmissionsButton extends StatelessWidget {
  const _MySubmissionsButton({
    this.enabled = true,
    this.onTap,
  });

  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = enabled
        ? const Color(0xFF8B5CF6).withValues(alpha: 0.55)
        : AppColors.white.withValues(alpha: 0.14);
    final background = enabled
        ? const Color(0xFF312651)
        : const Color(0xFF334155).withValues(alpha: 0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    AppStrings.mySubmissions,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.45),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Icon(
                  Icons.inventory_2_outlined,
                  color: enabled
                      ? AppColors.white
                      : AppColors.white.withValues(alpha: 0.45),
                  size: 15.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExclusiveUpgradeLockedOverlay extends StatelessWidget {
  const _ExclusiveUpgradeLockedOverlay({this.onUpgrade});

  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: _slate900.withValues(alpha: 0.58),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, color: _gold, size: 34.sp),
              SizedBox(height: 12.h),
              Text(
                AppStrings.exclusiveOnlyTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _gold,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 18.h),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onUpgrade,
                  borderRadius: BorderRadius.circular(999),
                  child: Ink(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _gold.withValues(alpha: 0.55)),
                      boxShadow: [
                        BoxShadow(
                          color: _gold.withValues(alpha: 0.18),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.workspace_premium_rounded,
                            color: _gold, size: 16.sp),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            AppStrings.switchToExclusiveAgency,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _gold,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _NextRankLockedOverlay extends StatelessWidget {
  const _NextRankLockedOverlay();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: _slate900.withValues(alpha: 0.58),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, color: _gold, size: 34.sp),
              SizedBox(height: 12.h),
              Text(
                AppStrings.opensAtNextRank,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _gold,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
