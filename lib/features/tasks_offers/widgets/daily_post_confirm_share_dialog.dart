import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/daily_posts_repository.dart';
import '../models/daily_post_share.dart';
import '../models/publishing_platform.dart';
import 'publishing_dialog_transition.dart';

const Color _dialogBg = Color(0xFF0B1220);
const Color _headerBg = Color(0xFF101827);
const Color _fieldBg = Color(0xFF121A2B);

Future<bool?> showDailyPostConfirmShareDialog(
  BuildContext context, {
  required DailyPostShare share,
}) {
  return showPublishingSlideDialog<bool>(
    context,
    child: DailyPostConfirmShareDialog(share: share),
  );
}

class DailyPostConfirmShareDialog extends StatefulWidget {
  const DailyPostConfirmShareDialog({super.key, required this.share});

  final DailyPostShare share;

  @override
  State<DailyPostConfirmShareDialog> createState() =>
      _DailyPostConfirmShareDialogState();
}

class _DailyPostConfirmShareDialogState extends State<DailyPostConfirmShareDialog> {
  final _repository = DailyPostsRepository();
  final _urlCtrl = TextEditingController();
  String? _urlError;
  String? _submitError;
  bool _submitting = false;

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    if (!isValidPublishingUrl(_urlCtrl.text)) {
      _urlError = AppStrings.invalidPostLink;
      return false;
    }
    _urlError = null;
    return true;
  }

  Future<void> _submit() async {
    if (!_validate()) {
      setState(() {});
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      await _repository.confirmShare(
        shareId: widget.share.id,
        url: _urlCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on DailyPostsException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = e.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitError = AppStrings.shareConfirmError;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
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
              constraints: BoxConstraints(maxWidth: 420.w),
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
                            '${AppStrings.confirmShareTitle} - ${widget.share.displayRequestDate}',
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
                          onPressed: _submitting
                              ? null
                              : () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.white.withValues(alpha: 0.7),
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(14.w, 14.h, 14.w, 10.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                              color: AppColors.white.withValues(alpha: 0.55),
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
                            fillColor: _fieldBg,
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
                  Padding(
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
                                      Transform.rotate(
                                        angle: -0.785398,
                                        child: Icon(
                                          Icons.send_rounded,
                                          size: 15.sp,
                                        ),
                                      ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        AppStrings.submitTask,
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
                            onPressed: _submitting
                                ? null
                                : () => Navigator.pop(context),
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
