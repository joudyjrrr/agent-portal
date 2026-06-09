import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_cycle.dart';

const Color _dialogBg = Color(0xFF0B121E);
const Color _confirmBlue = Color(0xFF2563EB);
final DateTime _minBatchStartDate = DateTime(2026, 1, 1);

Future<bool?> showAddPromoBonusBatchDialog(
  BuildContext context, {
  required int cycleId,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => AddPromoBonusBatchDialog(cycleId: cycleId),
  );
}

class AddPromoBonusBatchDialog extends StatefulWidget {
  const AddPromoBonusBatchDialog({super.key, required this.cycleId});

  final int cycleId;

  @override
  State<AddPromoBonusBatchDialog> createState() =>
      _AddPromoBonusBatchDialogState();
}

class _AddPromoBonusBatchDialogState extends State<AddPromoBonusBatchDialog> {
  final _repository = PromoBonusRepository();
  late DateTime _startAt;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startAt = now.isBefore(_minBatchStartDate) ? _minBatchStartDate : now;
  }

  String get _displayValue {
    final local = _startAt.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute';
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startAt.isBefore(_minBatchStartDate)
          ? _minBatchStartDate
          : _startAt,
      firstDate: _minBatchStartDate,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.teal,
              surface: _dialogBg,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startAt),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.teal,
              surface: _dialogBg,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (time == null || !mounted) return;

    setState(() {
      _startAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (_startAt.isBefore(_minBatchStartDate)) {
      setState(() => _error = AppStrings.promoBonusBatchDateTooEarly);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _repository.addBatch(
        cycleId: widget.cycleId,
        startAt: _startAt,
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
        _error = AppStrings.addPromoBonusBatchError;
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

        return Dialog(
          backgroundColor: _dialogBg,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
            side: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420.w),
            child: Padding(
              padding: EdgeInsets.fromLTRB(8.w, 8.h, 16.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed:
                            _submitting ? null : () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        AppStrings.newPromoBonusBatch,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(width: 48.w),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppStrings.promoBonusBatchStartDate,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.55),
                      fontSize: 11.sp,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Material(
                    color: AppColors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12.r),
                    child: InkWell(
                      onTap: _submitting ? null : _pickDateTime,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _displayValue,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    AppStrings.promoBonusBatchDateHint,
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      color: AppColors.white
                                          .withValues(alpha: 0.45),
                                      fontSize: 10.sp,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.white.withValues(alpha: 0.55),
                                  size: 20.sp,
                                ),
                              ],
                            ),
                          ],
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
                  SizedBox(height: 16.h),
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
                          onPressed: _submitting ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: _confirmBlue,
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
                              : Text(AppStrings.saveLabel),
                        ),
                      ),
                    ],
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
