import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_beneficiary.dart';
import '../models/promo_bonus_cycle.dart';
import 'add_promo_bonus_beneficiary_dialog.dart';
import 'delete_promo_bonus_beneficiary_dialog.dart';
import 'promo_bonus_ui_styles.dart';

Future<bool?> showPromoBonusBeneficiariesDialog(
  BuildContext context, {
  required int batchId,
  required int batchNumber,
  required int beneficiariesCount,
  required bool canManageBeneficiaries,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => PromoBonusBeneficiariesDialog(
      batchId: batchId,
      batchNumber: batchNumber,
      initialCount: beneficiariesCount,
      canManageBeneficiaries: canManageBeneficiaries,
    ),
  );
}

class PromoBonusBeneficiariesDialog extends StatefulWidget {
  const PromoBonusBeneficiariesDialog({
    super.key,
    required this.batchId,
    required this.batchNumber,
    required this.initialCount,
    required this.canManageBeneficiaries,
  });

  final int batchId;
  final int batchNumber;
  final int initialCount;
  final bool canManageBeneficiaries;

  @override
  State<PromoBonusBeneficiariesDialog> createState() =>
      _PromoBonusBeneficiariesDialogState();
}

class _PromoBonusBeneficiariesDialogState
    extends State<PromoBonusBeneficiariesDialog> {
  final _repository = PromoBonusRepository();

  bool _loading = true;
  String? _error;
  PromoBonusBeneficiariesPage? _page;
  int _currentPage = 1;
  var _changed = false;
  late int _totalCount;

  @override
  void initState() {
    super.initState();
    _totalCount = widget.initialCount;
    _load(page: 1);
  }

  Future<void> _load({required int page}) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final pageData = await _repository.fetchBeneficiaries(
        batchId: widget.batchId,
        page: page,
      );
      if (!mounted) return;
      setState(() {
        _page = pageData;
        _currentPage =
            pageData.currentPage == 0 ? page : pageData.currentPage;
        _totalCount = pageData.total;
        _loading = false;
      });
    } on PromoBonusException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadBeneficiariesError;
        _loading = false;
      });
    }
  }

  Future<void> _openAddBeneficiary() async {
    if (!widget.canManageBeneficiaries) return;

    final added = await showAddPromoBonusBeneficiaryDialog(
      context,
      batchId: widget.batchId,
      batchNumber: widget.batchNumber,
    );
    if (added == true && mounted) {
      _changed = true;
      await _load(page: 1);
    }
  }

  Future<void> _deleteBeneficiary(PromoBonusBeneficiary beneficiary) async {
    if (!widget.canManageBeneficiaries) return;

    final deleted = await showDeletePromoBonusBeneficiaryDialog(
      context,
      beneficiaryId: beneficiary.id,
    );
    if (deleted == true && mounted) {
      _changed = true;
      final targetPage =
          _page != null && _page!.items.length == 1 && _currentPage > 1
              ? _currentPage - 1
              : _currentPage;
      await _load(page: targetPage);
    }
  }

  void _close() {
    if (!mounted) return;
    Navigator.pop(context, _changed ? true : null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        if (!mounted) return const SizedBox.shrink();

        final page = _page;
        final lastPage = page == null || page.lastPage == 0 ? 1 : page.lastPage;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            child: Container(
              constraints: BoxConstraints(maxWidth: 460.w, maxHeight: 0.85.sh),
              decoration: BoxDecoration(
                gradient: PromoBonusUiStyles.beneficiaryGradient,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.promoBonusBeneficiaries,
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              AppStrings.beneficiariesInBatch(_totalCount),
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.45),
                                fontSize: 10.sp,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (widget.canManageBeneficiaries)
                          Material(
                            color: PromoBonusUiStyles.addBeneficiaryBlue
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8.r),
                            child: InkWell(
                              onTap: _openAddBeneficiary,
                              borderRadius: BorderRadius.circular(8.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: PromoBonusUiStyles.addBeneficiaryBlue
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_add_alt_1_rounded,
                                      color:
                                          PromoBonusUiStyles.addBeneficiaryBlue,
                                      size: 13.sp,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      AppStrings.addBeneficiary,
                                      style: TextStyle(
                                        color: PromoBonusUiStyles
                                            .addBeneficiaryBlue,
                                        fontSize: 9.5.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (widget.canManageBeneficiaries) SizedBox(width: 8.w),
                        Container(
                          width: 24.w,
                          height: 24.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: PromoBonusUiStyles.addBeneficiaryBlue
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$_totalCount',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _close,
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                Divider(
                  height: 20.h,
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
                Expanded(
                  child: _loading && page == null
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.teal,
                          ),
                        )
                      : _error != null && page == null
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _error!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.white
                                            .withValues(alpha: 0.55),
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    TextButton(
                                      onPressed: () => _load(page: _currentPage),
                                      child: Text(AppStrings.retry),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : page == null || page.items.isEmpty
                              ? Center(
                                  child: Text(
                                    AppStrings.noBeneficiaries,
                                    style: TextStyle(
                                      color: AppColors.white
                                          .withValues(alpha: 0.55),
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                  ),
                                  itemCount: page.items.length,
                                  separatorBuilder: (_, _) =>
                                      SizedBox(height: 10.h),
                                  itemBuilder: (context, index) {
                                    return _BeneficiaryCard(
                                      beneficiary: page.items[index],
                                      onDelete: widget.canManageBeneficiaries
                                          ? () => _deleteBeneficiary(
                                                page.items[index],
                                              )
                                          : null,
                                    );
                                  },
                                ),
                ),
                if (page != null && lastPage > 1)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: _currentPage > 1 && !_loading
                              ? () => _load(page: _currentPage - 1)
                              : null,
                          child: Text(AppStrings.previous),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          AppStrings.pageOf(_currentPage, lastPage),
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.7),
                            fontSize: 11.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        OutlinedButton(
                          onPressed:
                              _currentPage < lastPage && !_loading
                                  ? () => _load(page: _currentPage + 1)
                                  : null,
                          child: Text(AppStrings.next),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}

class _BeneficiaryCard extends StatelessWidget {
  const _BeneficiaryCard({
    required this.beneficiary,
    this.onDelete,
  });

  final PromoBonusBeneficiary beneficiary;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: PromoBonusUiStyles.beneficiarySectionDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: const Color(0xFF7C2D12),
                child: Text(
                  beneficiary.initials,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  beneficiary.name,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: 32.w,
                    minHeight: 32.w,
                  ),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: const Color(0xFFFDA4AF),
                    size: 18.sp,
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  beneficiary.email,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.75),
                    fontSize: 11.sp,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Icon(
                Icons.mail_outline_rounded,
                size: 14.sp,
                color: AppColors.white.withValues(alpha: 0.45),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Text(
                beneficiary.displayCreatedAt,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.45),
                  fontSize: 10.sp,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12.sp,
                      color: const Color(0xFF4ADE80),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      beneficiary.country,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.82),
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
