import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/daily_posts_repository.dart';
import '../models/daily_post_share.dart';
import 'publishing_dialog_transition.dart';
import 'tasks_offers_dialog_shell.dart';

Future<void> showDailyPostMySharesDialog(
  BuildContext context, {
  String? taskName,
}) {
  return showPublishingSlideDialog<void>(
    context,
    child: DailyPostMySharesDialog(taskName: taskName),
  );
}

class DailyPostMySharesDialog extends StatefulWidget {
  const DailyPostMySharesDialog({super.key, this.taskName});

  final String? taskName;

  @override
  State<DailyPostMySharesDialog> createState() =>
      _DailyPostMySharesDialogState();
}

class _DailyPostMySharesDialogState extends State<DailyPostMySharesDialog> {
  final _repository = DailyPostsRepository();
  bool _loading = true;
  String? _error;
  List<DailyPostShare> _shares = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final shares = await _repository.fetchMyHistory();
      if (!mounted) return;
      setState(() {
        _shares = shares;
        _loading = false;
      });
    } on DailyPostsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadSubmissionsHistoryError;
        _loading = false;
      });
    }
  }

  String get _title {
    final taskName = widget.taskName?.trim();
    if (taskName == null || taskName.isEmpty) {
      return AppStrings.mySubmissionsHistory;
    }
    return '${AppStrings.mySubmissionsHistory} • $taskName';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return TasksOffersDialogShell(
          title: _title,
          body: _loading
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.teal),
                  ),
                )
              : _error != null
                  ? _MessageBox(message: _error!, onRetry: _load)
                  : _shares.isEmpty
                      ? _MessageBox(message: AppStrings.noSubmissionsHistory)
                      : ListView.separated(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            14.w,
                            14.h,
                            14.w,
                            14.h,
                          ),
                          itemCount: _shares.length,
                          separatorBuilder: (_, _) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            return _DailyPostShareHistoryCard(
                              share: _shares[index],
                            );
                          },
                        ),
        );
      },
    );
  }
}

class _DailyPostShareHistoryCard extends StatelessWidget {
  const _DailyPostShareHistoryCard({required this.share});

  final DailyPostShare share;

  @override
  Widget build(BuildContext context) {
    final statusStyle = _statusStyle(share.status);
    final url = share.displayUrl;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: tasksOffersTileDecoration(
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusBadge(
                label: statusStyle.label,
                color: statusStyle.color,
                background: statusStyle.background,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.requestDateLabel} ${share.displayRequestDate}',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.88),
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${AppStrings.requestTimeLabel} ${share.displayRequestedAt}',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.88),
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (url != null) ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: tasksOffersUrlBoxBg,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.link_rounded,
                    color: AppColors.white.withValues(alpha: 0.55),
                    size: 16.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      url,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.88),
                        fontSize: 11.sp,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 10.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.sharedAtLabel,
                  style: TextStyle(color: tasksOffersMutedText, fontSize: 10.sp),
                ),
                SizedBox(width: 6.w),
                Text(
                  share.displaySharedAt,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.88),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ({String label, Color color, Color background}) _statusStyle(int status) {
    return switch (status) {
      0 => (
          label: AppStrings.submissionStatusPending,
          color: const Color(0xFFFBBF24),
          background: const Color(0xFF422006).withValues(alpha: 0.55),
        ),
      3 => (
          label: AppStrings.submissionStatusSubmitted,
          color: const Color(0xFF60A5FA),
          background: const Color(0xFF1E3A8A).withValues(alpha: 0.55),
        ),
      4 => (
          label: AppStrings.submissionStatusVerified,
          color: const Color(0xFF4ADE80),
          background: const Color(0xFF14532D).withValues(alpha: 0.55),
        ),
      _ => (
          label: AppStrings.submissionStatusSubmitted,
          color: const Color(0xFF60A5FA),
          background: const Color(0xFF1E3A8A).withValues(alpha: 0.55),
        ),
    };
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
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
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.40)),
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

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 48.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: tasksOffersMutedText, fontSize: 13.sp),
          ),
          if (onRetry != null) ...[
            SizedBox(height: 10.h),
            TextButton(onPressed: onRetry, child: Text(AppStrings.retry)),
          ],
        ],
      ),
    );
  }
}
