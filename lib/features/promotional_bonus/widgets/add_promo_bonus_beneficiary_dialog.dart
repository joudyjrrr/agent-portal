import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/arab_countries.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_cycle.dart';
import 'promo_bonus_ui_styles.dart';

const Color _confirmBlue = Color(0xFF2563EB);
const Color _dropdownBg = Color(0xFF0C1D3A);

Color get _fieldFill => AppColors.white.withValues(alpha: 0.1);

Future<bool?> showAddPromoBonusBeneficiaryDialog(
  BuildContext context, {
  required int batchId,
  required int batchNumber,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => AddPromoBonusBeneficiaryDialog(
      batchId: batchId,
      batchNumber: batchNumber,
    ),
  );
}

class AddPromoBonusBeneficiaryDialog extends StatefulWidget {
  const AddPromoBonusBeneficiaryDialog({
    super.key,
    required this.batchId,
    required this.batchNumber,
  });

  final int batchId;
  final int batchNumber;

  @override
  State<AddPromoBonusBeneficiaryDialog> createState() =>
      _AddPromoBonusBeneficiaryDialogState();
}

class _AddPromoBonusBeneficiaryDialogState
    extends State<AddPromoBonusBeneficiaryDialog> {
  final _repository = PromoBonusRepository();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String? _country;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = AppStrings.nameRequired);
      return;
    }
    if (!email.contains('@')) {
      setState(() => _error = AppStrings.invalidEmail);
      return;
    }
    if (_country == null || _country!.isEmpty) {
      setState(() => _error = AppStrings.selectCountry);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _repository.addBeneficiary(
        batchId: widget.batchId,
        name: name,
        email: email,
        country: _country!,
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
        _error = AppStrings.addBeneficiaryError;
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.addBeneficiary,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            AppStrings.promoBonusBatchNumber(
                              widget.batchNumber,
                            ),
                            style: TextStyle(
                              color: PromoBonusUiStyles.addBeneficiaryBlue,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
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
                  SizedBox(height: 12.h),
                  _FieldLabel(text: AppStrings.nameLabel),
                  SizedBox(height: 6.h),
                  _TextField(
                    controller: _nameCtrl,
                    hint: AppStrings.fullNameLabel,
                    enabled: !_submitting,
                  ),
                  SizedBox(height: 12.h),
                  _FieldLabel(text: AppStrings.email),
                  SizedBox(height: 6.h),
                  _TextField(
                    controller: _emailCtrl,
                    hint: 'email@example.com',
                    enabled: !_submitting,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                  ),
                  SizedBox(height: 12.h),
                  _FieldLabel(text: AppStrings.country),
                  SizedBox(height: 6.h),
                  _CountryDropdown(
                    value: _country,
                    enabled: !_submitting,
                    onChanged: (value) =>
                        setState(() => _country = value),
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
                              : Text(AppStrings.addLabel),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: TextStyle(
          color: AppColors.white.withValues(alpha: 0.55),
          fontSize: 11.sp,
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.hint,
    required this.enabled,
    this.keyboardType,
    this.textDirection = TextDirection.rtl,
  });

  final TextEditingController controller;
  final String hint;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textAlign: TextAlign.start,
      textDirection: textDirection,
      style: TextStyle(
        color: AppColors.white.withValues(alpha: 0.92),
        fontSize: 12.sp,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.white.withValues(alpha: 0.35),
          fontSize: 12.sp,
        ),
        filled: true,
        fillColor: _fieldFill,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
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
    );
  }
}

class _CountryDropdown extends StatelessWidget {
  const _CountryDropdown({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String? value;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        filled: true,
        fillColor: _fieldFill,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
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
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          alignment: AlignmentDirectional.centerStart,
          hint: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppStrings.country,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.35),
                fontSize: 12.sp,
              ),
            ),
          ),
          dropdownColor: _dropdownBg,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.white.withValues(alpha: 0.55),
          ),
          items: [
            for (final country in ArabCountries.list)
              DropdownMenuItem(
                value: country,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  country,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.92),
                    fontSize: 12.sp,
                  ),
                ),
              ),
          ],
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}
