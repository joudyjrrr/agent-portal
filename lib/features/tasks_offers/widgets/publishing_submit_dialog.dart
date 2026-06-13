import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/publishing_submissions_repository.dart';
import '../models/publishing_platform.dart';
import '../models/publishing_task.dart';
import 'publishing_dialog_transition.dart';
import 'tasks_offers_dialog_shell.dart';

Future<bool?> showPublishingSubmitDialog(
  BuildContext context, {
  required PublishingTask task,
}) {
  return showPublishingSlideDialog<bool>(
    context,
    child: PublishingSubmitDialog(task: task),
  );
}

class PublishingSubmitDialog extends StatefulWidget {
  const PublishingSubmitDialog({super.key, required this.task});

  final PublishingTask task;

  @override
  State<PublishingSubmitDialog> createState() => _PublishingSubmitDialogState();
}

class _PublishingSubmitDialogState extends State<PublishingSubmitDialog> {
  final _repository = PublishingSubmissionsRepository();
  final _urlCtrl = TextEditingController();
  int? _selectedPlatform;
  String? _urlError;
  String? _platformError;
  String? _submitError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final platforms = widget.task.allowedPlatforms;
    if (platforms.length == 1) {
      _selectedPlatform = platforms.first;
    }
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  List<PublishingPlatform> get _platforms {
    final arabic = LocaleController.instance.isArabic;
    return widget.task.allowedPlatforms
        .map(PublishingPlatform.forId)
        .whereType<PublishingPlatform>()
        .toList()
      ..sort((a, b) => a.label(arabic).compareTo(b.label(arabic)));
  }

  bool _validate() {
    final url = _urlCtrl.text.trim();
    var valid = true;

    if (_selectedPlatform == null) {
      _platformError = AppStrings.selectPlatformRequired;
      valid = false;
    } else {
      _platformError = null;
    }

    if (!isValidPublishingUrl(url)) {
      _urlError = AppStrings.invalidPostLink;
      valid = false;
    } else {
      _urlError = null;
    }

    return valid;
  }

  Future<void> _submit() async {
    if (!_validate()) {
      setState(() {});
      return;
    }

    final taskId = widget.task.id;
    if (taskId == null) {
      setState(() => _submitError = AppStrings.taskIdMissing);
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      await _repository.addSubmission(
        taskId: taskId,
        platform: _selectedPlatform!,
        url: _urlCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on PublishingSubmissionException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = e.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitError = AppStrings.submissionSendError;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final arabic = LocaleController.instance.isArabic;
        final platforms = _platforms;

        return TasksOffersDialogShell(
          title:
              '${AppStrings.submitPostTitle} • ${AppStrings.publishingTaskName(widget.task.name)}',
          closeEnabled: !_submitting,
          body: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(14.w, 14.h, 14.w, 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.selectPlatform,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.82),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  alignment: WrapAlignment.start,
                  textDirection: LocaleController.instance.textDirection,
                  children: platforms.map((platform) {
                    final selected = _selectedPlatform == platform.id;
                    return _PlatformChip(
                      platform: platform,
                      selected: selected,
                      arabic: arabic,
                      onTap: _submitting
                          ? null
                          : () => setState(() {
                                _selectedPlatform = platform.id;
                                _platformError = null;
                              }),
                    );
                  }).toList(),
                ),
                if (_platformError != null) ...[
                  SizedBox(height: 6.h),
                  Text(
                    _platformError!,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      color: AppColors.accentRed,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.postLinkLabel,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.82),
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.link_rounded,
                      color: tasksOffersMutedText,
                      size: 14.sp,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: _urlCtrl,
                  enabled: !_submitting,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.start,
                  textDirection: TextDirection.ltr,
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13.sp,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.postLinkPlaceholder,
                    hintStyle: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.35),
                      fontSize: 12.sp,
                    ),
                    filled: true,
                    fillColor: tasksOffersInputBg,
                    contentPadding: EdgeInsetsDirectional.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.teal.withValues(alpha: 0.65),
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: const BorderSide(
                        color: AppColors.accentRed,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: const BorderSide(
                        color: AppColors.accentRed,
                      ),
                    ),
                    errorText: _urlError,
                    errorStyle: TextStyle(fontSize: 11.sp),
                  ),
                  onChanged: (_) {
                    if (_urlError != null) {
                      setState(() => _urlError = null);
                    }
                  },
                ),
                if (_submitError != null) ...[
                  SizedBox(height: 10.h),
                  Text(
                    _submitError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.accentRed,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
          footer: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(14.w, 0, 14.w, 14.h),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      disabledBackgroundColor:
                          AppColors.teal.withValues(alpha: 0.45),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: _submitting
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Builder(
                                builder: (context) {
                                  final isRtl = Directionality.of(context) ==
                                      TextDirection.rtl;
                                  return Transform.rotate(
                                    angle: isRtl ? -0.785398 : 0.785398,
                                    child: Icon(
                                      Icons.send_rounded,
                                      size: 15.sp,
                                    ),
                                  );
                                },
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                AppStrings.sendSubmission,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _submitting ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.white,
                      side: BorderSide(
                        color: AppColors.white.withValues(alpha: 0.18),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      AppStrings.cancel,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlatformChip extends StatelessWidget {
  const _PlatformChip({
    required this.platform,
    required this.selected,
    required this.arabic,
    this.onTap,
  });

  final PublishingPlatform platform;
  final bool selected;
  final bool arabic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? AppColors.teal
        : AppColors.white.withValues(alpha: 0.10);
    final background = selected
        ? platform.selectedTint.withValues(alpha: 0.85)
        : AppColors.white.withValues(alpha: 0.04);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Ink(
          width: 78.w,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                platform.icon,
                color: AppColors.white,
                size: 18.sp,
              ),
              SizedBox(height: 6.h),
              Text(
                platform.label(arabic),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.92),
                  fontSize: 10.sp,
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
