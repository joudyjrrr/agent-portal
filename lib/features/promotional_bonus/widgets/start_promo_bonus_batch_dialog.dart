import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_cycle.dart';
import 'promo_bonus_ui_styles.dart';

const Color _startGreen = Color(0xFF059669);

Color get _fieldFill => AppColors.white.withValues(alpha: 0.1);

Future<bool?> showStartPromoBonusBatchDialog(
  BuildContext context, {
  required int batchId,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => StartPromoBonusBatchDialog(batchId: batchId),
  );
}

class StartPromoBonusBatchDialog extends StatefulWidget {
  const StartPromoBonusBatchDialog({super.key, required this.batchId});

  final int batchId;

  @override
  State<StartPromoBonusBatchDialog> createState() =>
      _StartPromoBonusBatchDialogState();
}

class _StartPromoBonusBatchDialogState extends State<StartPromoBonusBatchDialog> {
  final _repository = PromoBonusRepository();
  final _urlCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final meetUrl = _urlCtrl.text.trim();
    if (meetUrl.isEmpty) {
      setState(() => _error = AppStrings.meetingLinkRequired);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _repository.startBatch(
        batchId: widget.batchId,
        meetUrl: meetUrl,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on PromoBonusException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.startBatchError;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        if (!mounted) return const SizedBox.shrink();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Container(
              constraints: BoxConstraints(maxWidth: 420.w),
              decoration: BoxDecoration(
                gradient: PromoBonusUiStyles.beneficiaryGradient,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36.w,
                          height: 36.w,
                          decoration: BoxDecoration(
                            color: AppColors.teal.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: AppColors.teal.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Icon(
                            Icons.link_rounded,
                            color: AppColors.teal,
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            AppStrings.promoBonusMeetingLink,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed:
                              _submitting ? null : () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    TextField(
                      controller: _urlCtrl,
                      enabled: !_submitting,
                      textAlign: TextAlign.start,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.url,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.92),
                        fontSize: 12.sp,
                      ),
                      decoration: InputDecoration(
                        hintText: AppStrings.meetingLinkHint,
                        hintStyle: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.35),
                          fontSize: 12.sp,
                        ),
                        filled: true,
                        fillColor: _fieldFill,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      SizedBox(height: 10.h),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.accentRed,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                    Divider(
                      height: 24.h,
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                _submitting ? null : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: BorderSide(
                                color: AppColors.white.withValues(alpha: 0.2),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: Text(AppStrings.cancel),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _submitting ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: _startGreen,
                              foregroundColor: AppColors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            icon: _submitting
                                ? SizedBox(
                                    width: 16.w,
                                    height: 16.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : Icon(Icons.play_arrow_rounded, size: 18.sp),
                            label: Text(AppStrings.startBatch),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
