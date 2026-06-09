import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_cycle.dart';
import 'promo_bonus_ui_styles.dart';

const Color _deleteRed = Color(0xFFEF4444);

Future<bool?> showDeletePromoBonusBeneficiaryDialog(
  BuildContext context, {
  required int beneficiaryId,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => DeletePromoBonusBeneficiaryDialog(
      beneficiaryId: beneficiaryId,
    ),
  );
}

class DeletePromoBonusBeneficiaryDialog extends StatefulWidget {
  const DeletePromoBonusBeneficiaryDialog({
    super.key,
    required this.beneficiaryId,
  });

  final int beneficiaryId;

  @override
  State<DeletePromoBonusBeneficiaryDialog> createState() =>
      _DeletePromoBonusBeneficiaryDialogState();
}

class _DeletePromoBonusBeneficiaryDialogState
    extends State<DeletePromoBonusBeneficiaryDialog> {
  final _repository = PromoBonusRepository();
  bool _submitting = false;
  String? _error;

  Future<void> _confirmDelete() async {
    if (_submitting) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _repository.deleteBeneficiary(beneficiaryId: widget.beneficiaryId);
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
        _error = AppStrings.deleteBeneficiaryError;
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
            insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Container(
              constraints: BoxConstraints(maxWidth: 360.w),
              decoration: BoxDecoration(
                gradient: PromoBonusUiStyles.beneficiaryGradient,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(12.w, 8.h, 16.w, 16.h),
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
                            color: const Color(0xFF7C2D12).withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: const Color(0xFFFDA4AF),
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            AppStrings.deleteBeneficiary,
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
                    Divider(
                      height: 20.h,
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.accentRed,
                          fontSize: 11.sp,
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],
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
                          child: FilledButton(
                            onPressed: _submitting ? null : _confirmDelete,
                            style: FilledButton.styleFrom(
                              backgroundColor: _deleteRed,
                              foregroundColor: AppColors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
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
                                : Text(AppStrings.deleteLabel),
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
