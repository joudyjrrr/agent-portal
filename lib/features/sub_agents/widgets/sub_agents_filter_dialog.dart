import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../models/sub_agents_filters.dart';

const Color _purple = Color(0xFF9333EA);
const Color _fieldBg = Color(0xFF12244A);

Future<SubAgentsFilters?> showSubAgentsFilterDialog(
  BuildContext context, {
  required SubAgentsFilters initial,
}) {
  return showDialog<SubAgentsFilters>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => SubAgentsFilterDialog(initial: initial),
  );
}

class SubAgentsFilterDialog extends StatefulWidget {
  const SubAgentsFilterDialog({super.key, required this.initial});

  final SubAgentsFilters initial;

  @override
  State<SubAgentsFilterDialog> createState() => _SubAgentsFilterDialogState();
}

class _SubAgentsFilterDialogState extends State<SubAgentsFilterDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _accountCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initial.name);
    _accountCtrl = TextEditingController(text: widget.initial.accountNumber);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _accountCtrl.dispose();
    super.dispose();
  }

  SubAgentsFilters _buildFilters() {
    return SubAgentsFilters(
      name: _nameCtrl.text.trim(),
      accountNumber: _accountCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: DecoratedBox(
                decoration: appProfileDialogDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
                      child: Row(
                        children: [
                          Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: _purple.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: _purple.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: _purple,
                              size: 18.sp,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            AppStrings.filters,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: AppColors.white),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FilterField(
                            label: AppStrings.subAgentName,
                            controller: _nameCtrl,
                          ),
                          SizedBox(height: 12.h),
                          _FilterField(
                            label: AppStrings.accountNumber,
                            controller: _accountCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 14.h),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: () =>
                                  Navigator.pop(context, _buildFilters()),
                              style: FilledButton.styleFrom(
                                backgroundColor: _purple,
                                foregroundColor: AppColors.white,
                                padding: EdgeInsets.symmetric(vertical: 13.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              child: Text(
                                AppStrings.applyFilters,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                    AppColors.white.withValues(alpha: 0.7),
                                side: BorderSide(
                                  color: AppColors.white.withValues(alpha: 0.15),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 13.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              child: Text(
                                AppStrings.cancel,
                                style: TextStyle(fontSize: 13.sp),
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
          ),
        );
      },
    );
  }
}

class _FilterField extends StatelessWidget {
  const _FilterField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.55),
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 5.h),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: TextStyle(color: AppColors.white, fontSize: 13.sp),
          decoration: InputDecoration(
            filled: true,
            fillColor: _fieldBg,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(
                color: AppColors.white.withValues(alpha: 0.1),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(
                color: AppColors.white.withValues(alpha: 0.1),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: _purple.withValues(alpha: 0.6)),
            ),
          ),
        ),
      ],
    );
  }
}
