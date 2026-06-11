import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../models/company_request.dart';
import '../models/publishing_platform.dart';
import '../models/publishing_submission_item.dart';
import '../models/publishing_task.dart';
import 'company_request_submit_dialog.dart';
import 'publishing_dialog_transition.dart';
import 'tasks_offers_dialog_shell.dart';

Future<bool?> showCompanyRequestsDialog(
  BuildContext context, {
  required PublishingTask task,
}) {
  return showPublishingSlideDialog<bool>(
    context,
    child: CompanyRequestsDialog(task: task),
  );
}

class CompanyRequestsDialog extends StatelessWidget {
  const CompanyRequestsDialog({super.key, required this.task});

  final PublishingTask task;

  Future<void> _openSubmit(
    BuildContext context,
    CompanyRequest request,
  ) async {
    final submitted = await showCompanyRequestSubmitDialog(
      context,
      task: task,
      request: request,
    );
    if (submitted == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final arabic = LocaleController.instance.isArabic;
        final requests = task.companyRequests;

        return TasksOffersDialogShell(
          title:
              '${AppStrings.companyRequestsDialogTitle} • ${AppStrings.publishingTaskName(task.name)}',
          body: requests.isEmpty
              ? _MessageBox(message: AppStrings.noCompanyRequests)
              : ListView.separated(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    14.w,
                    14.h,
                    14.w,
                    14.h,
                  ),
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    return _CompanyRequestCard(
                      request: requests[index],
                      arabic: arabic,
                      onSubmit: requests[index].canSubmit
                          ? () => _openSubmit(context, requests[index])
                          : null,
                    );
                  },
                ),
        );
      },
    );
  }
}

class _CompanyRequestCard extends StatelessWidget {
  const _CompanyRequestCard({
    required this.request,
    required this.arabic,
    this.onSubmit,
  });

  final CompanyRequest request;
  final bool arabic;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final platform = PublishingPlatform.forId(request.platform);
    final platformTint =
        platform?.selectedTint ?? const Color(0xFF0E7490);
    final statusStyle = _statusStyle(request.submissionStatus);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: tasksOffersTileDecoration(
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                            PublishingPlatform.iconFor(request.platform),
                            color: AppColors.white,
                            size: 13.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            PublishingPlatform.labelFor(
                              request.platform,
                              arabic,
                            ),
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
                if (request.note != null && request.note!.trim().isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    request.note!.trim(),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      color: tasksOffersMutedText,
                      fontSize: 10.sp,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _StatusBadge(
                label: statusStyle.label,
                color: statusStyle.color,
                background: statusStyle.background,
              ),
              if (onSubmit != null) ...[
                SizedBox(width: 8.w),
                _SubmitChip(onTap: onSubmit!),
              ],
            ],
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
          color: const Color(0xFF60A5FA),
          background: const Color(0xFF1E3A8A).withValues(alpha: 0.55),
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            color: color,
            size: 12.sp,
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitChip extends StatelessWidget {
  const _SubmitChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: const Color(0xFF084D5E),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: const Color(0xFF0E4465).withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Builder(
                builder: (context) {
                  final isRtl =
                      Directionality.of(context) == TextDirection.rtl;
                  return Transform.rotate(
                    angle: isRtl ? -0.785398 : 0.785398,
                    child: Icon(
                      Icons.send_rounded,
                      color: AppColors.white,
                      size: 13.sp,
                    ),
                  );
                },
              ),
              SizedBox(width: 5.w),
              Text(
                AppStrings.submitTask,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 48.h),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: tasksOffersMutedText, fontSize: 13.sp),
      ),
    );
  }
}
