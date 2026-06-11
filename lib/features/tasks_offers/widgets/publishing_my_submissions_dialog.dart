import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/publishing_submissions_repository.dart';
import '../models/publishing_platform.dart';
import '../models/publishing_submission_item.dart';
import '../models/publishing_task.dart';
import 'publishing_dialog_transition.dart';
import 'tasks_offers_dialog_shell.dart';

class PublishingMySubmissionsDialog extends StatefulWidget {
  const PublishingMySubmissionsDialog({super.key, required this.task});

  final PublishingTask task;

  @override
  State<PublishingMySubmissionsDialog> createState() =>
      _PublishingMySubmissionsDialogState();
}

class _PublishingMySubmissionsDialogState
    extends State<PublishingMySubmissionsDialog> {
  final _repository = PublishingSubmissionsRepository();
  bool _loading = true;
  String? _error;
  List<PublishingSubmissionItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final taskId = widget.task.id;
    if (taskId == null) {
      setState(() {
        _loading = false;
        _error = AppStrings.taskIdMissing;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _repository.fetchMyHistory(taskId);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } on PublishingSubmissionHistoryException catch (e) {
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final arabic = LocaleController.instance.isArabic;

        return TasksOffersDialogShell(
          title:
              '${AppStrings.mySubmissionsHistory} • ${AppStrings.publishingTaskName(widget.task.name)}',
          body: _loading
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.teal),
                  ),
                )
              : _error != null
                  ? _MessageState(message: _error!, onRetry: _load)
                  : _items.isEmpty
                      ? _MessageState(message: AppStrings.noSubmissionsHistory)
                      : ListView.separated(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            14.w,
                            14.h,
                            14.w,
                            14.h,
                          ),
                          itemCount: _items.length,
                          separatorBuilder: (_, _) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            return _SubmissionHistoryCard(
                              item: _items[index],
                              arabic: arabic,
                            );
                          },
                        ),
        );
      },
    );
  }
}

Future<void> showPublishingMySubmissionsDialog(
  BuildContext context, {
  required PublishingTask task,
}) {
  return showPublishingSlideDialog<void>(
    context,
    child: PublishingMySubmissionsDialog(task: task),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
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

class _SubmissionHistoryCard extends StatelessWidget {
  const _SubmissionHistoryCard({
    required this.item,
    required this.arabic,
  });

  final PublishingSubmissionItem item;
  final bool arabic;

  String _formatSubmittedAt(DateTime? date) {
    if (date == null) return '-';
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-${day}T$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final platform = PublishingPlatform.forId(item.platform);
    final platformTint =
        platform?.selectedTint ?? const Color(0xFF7F1D1D);
    final statusStyle = _statusStyle(item.status);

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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.platformLabel,
                      style: TextStyle(
                        color: tasksOffersMutedText,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: platformTint.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PublishingPlatform.iconFor(item.platform),
                            color: AppColors.white,
                            size: 13.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            PublishingPlatform.labelFor(item.platform, arabic),
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                    item.url,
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
          SizedBox(height: 10.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.submissionTimeLabel,
                  style: TextStyle(color: tasksOffersMutedText, fontSize: 10.sp),
                ),
                SizedBox(width: 6.w),
                Text(
                  _formatSubmittedAt(item.submittedAt),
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

  ({String label, Color color, Color background}) _statusStyle(
    PublishingSubmissionStatus status,
  ) {
    return switch (status) {
      PublishingSubmissionStatus.pending => (
          label: AppStrings.submissionStatusPending,
          color: const Color(0xFFFBBF24),
          background: const Color(0xFF422006).withValues(alpha: 0.55),
        ),
      PublishingSubmissionStatus.submitted => (
          label: AppStrings.submissionStatusSubmitted,
          color: const Color(0xFF60A5FA),
          background: const Color(0xFF1E3A8A).withValues(alpha: 0.55),
        ),
      PublishingSubmissionStatus.verified => (
          label: AppStrings.submissionStatusVerified,
          color: const Color(0xFF4ADE80),
          background: const Color(0xFF14532D).withValues(alpha: 0.55),
        ),
      PublishingSubmissionStatus.rejected => (
          label: AppStrings.submissionStatusRejected,
          color: const Color(0xFFF87171),
          background: const Color(0xFF450A0A).withValues(alpha: 0.55),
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
