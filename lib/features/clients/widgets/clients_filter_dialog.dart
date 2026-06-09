import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../models/clients_filters.dart';

const Color _dialogBg = Color(0xFF0B0E1E);
const Color _purple = Color(0xFF9333EA);
const Color _fieldBg = Color(0xFF12162B);

Future<ClientsFilters?> showClientsFilterDialog(
  BuildContext context, {
  required ClientsFilters initial,
}) {
  return showDialog<ClientsFilters>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => ClientsFilterDialog(initial: initial),
  );
}

class ClientsFilterDialog extends StatefulWidget {
  const ClientsFilterDialog({super.key, required this.initial});

  final ClientsFilters initial;

  @override
  State<ClientsFilterDialog> createState() => _ClientsFilterDialogState();
}

class _ClientsFilterDialogState extends State<ClientsFilterDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _accountCtrl;
  late final TextEditingController _accountsCountCtrl;
  late final TextEditingController _emailCtrl;

  late String _country;
  late bool? _hasBonus;
  late bool? _funded;
  late bool? _isReferred;
  late bool? _kyc;
  late bool? _realFunded;

  static const _countries = [
    '',
    'Egypt',
    'Bahrain',
    'Syria',
    'Jordan',
    'Lebanon',
    'UAE',
    'Saudi Arabia',
  ];

  @override
  void initState() {
    super.initState();
    final f = widget.initial;
    _nameCtrl = TextEditingController(text: f.name);
    _accountCtrl = TextEditingController(text: f.accountNumber);
    _accountsCountCtrl = TextEditingController(text: f.accountsCount);
    _emailCtrl = TextEditingController(text: f.email);
    _country = f.country;
    _hasBonus = f.hasBonus;
    _funded = f.funded;
    _isReferred = f.isReferred;
    _kyc = f.kyc;
    _realFunded = f.realFunded;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _accountCtrl.dispose();
    _accountsCountCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  ClientsFilters _buildFilters() {
    return ClientsFilters(
      name: _nameCtrl.text.trim(),
      accountNumber: _accountCtrl.text.trim(),
      country: _country,
      email: _emailCtrl.text.trim(),
      accountsCount: _accountsCountCtrl.text.trim(),
      hasBonus: _hasBonus,
      funded: _funded,
      isReferred: _isReferred,
      kyc: _kyc,
      realFunded: _realFunded,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Dialog(
          backgroundColor: _dialogBg,
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 0.9.sh),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: AppColors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const Spacer(),
                      Text(
                        AppStrings.filters,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 8.w),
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
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _FilterField(
                                label: AppStrings.clientName,
                                controller: _nameCtrl,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _FilterField(
                                label: AppStrings.accountNumber,
                                controller: _accountCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Expanded(
                              child: _FilterDropdown(
                                label: AppStrings.country,
                                value: _country,
                                items: _countries,
                                onChanged: (v) =>
                                    setState(() => _country = v ?? ''),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _FilterField(
                                label: AppStrings.numberOfAccounts,
                                controller: _accountsCountCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        _FilterField(
                          label: AppStrings.email,
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 14.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _YesNoToggle(
                                label: AppStrings.hasBonus,
                                value: _hasBonus,
                                onChanged: (v) =>
                                    setState(() => _hasBonus = v),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _YesNoToggle(
                                label: AppStrings.depositingTrader,
                                value: _funded,
                                onChanged: (v) => setState(() => _funded = v),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _YesNoToggle(
                                label: AppStrings.referralBadge,
                                value: _isReferred,
                                onChanged: (v) =>
                                    setState(() => _isReferred = v),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _YesNoToggle(
                                label: AppStrings.verifiedBadge,
                                value: _kyc,
                                onChanged: (v) => setState(() => _kyc = v),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Expanded(
                              child: _YesNoToggle(
                                label: AppStrings.depositorsNoTrading,
                                value: _realFunded,
                                onChanged: (v) =>
                                    setState(() => _realFunded = v),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            const Expanded(child: SizedBox()),
                          ],
                        ),
                      ],
                    ),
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

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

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
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: _fieldBg,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value.isEmpty ? '' : value,
              isExpanded: true,
              dropdownColor: _fieldBg,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.white.withValues(alpha: 0.6),
                size: 18.sp,
              ),
              style: TextStyle(color: AppColors.white, fontSize: 13.sp),
              items: items
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(
                        c.isEmpty ? AppStrings.allCountries : c,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _YesNoToggle extends StatelessWidget {
  const _YesNoToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.85),
            fontSize: 10.5.sp,
            height: 1.2,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: _ToggleSegment(
                label: AppStrings.yes,
                selected: value == true,
                onTap: () => onChanged(value == true ? null : true),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: _ToggleSegment(
                label: AppStrings.no,
                selected: value == false,
                onTap: () => onChanged(value == false ? null : false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 7.h),
        decoration: BoxDecoration(
          color: selected ? _purple : _fieldBg,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: selected
                ? _purple
                : AppColors.white.withValues(alpha: 0.12),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.white,
            fontSize: 11.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
