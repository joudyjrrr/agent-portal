import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/publishing_submissions_repository.dart';
import '../models/publishing_platform.dart';
import '../models/publishing_submission_item.dart';
import '../models/publishing_task.dart';

const Color _dialogBg = Color(0xFF0B1220);
const Color _headerBg = Color(0xFF101827);
const Color _cardBg = Color(0xFF121A2B);
const Color _urlBoxBg = Color(0x667F1D1D);
const Color _mutedText = Color(0x8CFFFFFF);

Future<void> showPublishingMySubmissionsDialog(
  BuildContext context, {
  required PublishingTask task,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) {
      return PublishingMySubmissionsDialog(task: task);
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final slide = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );

      return SlideTransition(
        position: slide,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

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

        return Directionality(
          textDirection: LocaleController.instance.textDirection,
          child: Dialog(
            backgroundColor: _dialogBg,
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            alignment: AlignmentDirectional.center,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
              side: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.w, maxHeight: 0.82.sh),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: EdgeInsetsDirectional.fromSTEB(14.w, 8.h, 8.w, 12.h),
                    decoration: BoxDecoration(
                      color: _headerBg,
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${AppStrings.mySubmissionsHistory} • ${widget.task.name}',
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.white.withValues(alpha: 0.7),
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: _loading
                        ? Padding(
                            padding: EdgeInsets.symmetric(vertical: 48.h),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.teal,
                              ),
                            ),
                          )
                        : _error != null
                            ? _MessageState(
                                message: _error!,
                                onRetry: _load,
                              )
                            : _items.isEmpty
                                ? _MessageState(
                                    message: AppStrings.noSubmissionsHistory,
                                  )
                                : ListView.separated(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                      14.w,
                                      14.h,
                                      14.w,
                                      14.h,
                                    ),
                                    itemCount: _items.length,
                                    separatorBuilder: (_, _) =>
                                        SizedBox(height: 10.h),
                                    itemBuilder: (context, index) {
                                      return _SubmissionHistoryCard(
                                        item: _items[index],
                                        arabic: arabic,
                                      );
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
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
            style: TextStyle(color: _mutedText, fontSize: 13.sp),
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
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.platformLabel,
                      style: TextStyle(
                        color: _mutedText,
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
              _StatusBadge(
                label: statusStyle.label,
                color: statusStyle.color,
                background: statusStyle.background,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: _urlBoxBg,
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
                  style: TextStyle(color: _mutedText, fontSize: 10.sp),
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
