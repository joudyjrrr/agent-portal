import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../data/promo_bonus_repository.dart';
import '../models/promo_bonus_batch.dart';
import '../models/promo_bonus_cycle.dart';
import 'add_promo_bonus_beneficiary_dialog.dart';
import 'promo_bonus_beneficiaries_dialog.dart';
import 'promo_bonus_ui_styles.dart';
import 'start_promo_bonus_batch_dialog.dart';

const Color _startGreen = Color(0xFF059669);
const Color _completeBlue = Color(0xFF2563EB);

class PromoBonusBatchCard extends StatelessWidget {
  const PromoBonusBatchCard({
    super.key,
    required this.batch,
    this.onChanged,
  });

  final PromoBonusBatch batch;
  final VoidCallback? onChanged;
  static final _repository = PromoBonusRepository();

  void _notifyChanged(BuildContext context) {
    if (!context.mounted || onChanged == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onChanged?.call();
    });
  }

  Future<void> _openAddBeneficiary(BuildContext context) async {
    final added = await showAddPromoBonusBeneficiaryDialog(
      context,
      batchId: batch.id,
      batchNumber: batch.batchNumber,
    );
    if (!context.mounted) return;
    if (added == true) _notifyChanged(context);
  }

  Future<void> _openBeneficiariesList(BuildContext context) async {
    final changed = await showPromoBonusBeneficiariesDialog(
      context,
      batchId: batch.id,
      batchNumber: batch.batchNumber,
      beneficiariesCount: batch.beneficiariesCount,
      canManageBeneficiaries:
          batch.batchStatus == PromoBonusBatchStatus.newBatch,
    );
    if (!context.mounted) return;
    if (changed == true) _notifyChanged(context);
  }

  Future<void> _openStartBatch(BuildContext context) async {
    if (!batch.canStartBatch) return;

    final started = await showStartPromoBonusBatchDialog(
      context,
      batchId: batch.id,
    );
    if (!context.mounted) return;
    if (started == true) _notifyChanged(context);
  }

  Future<void> _completeBatch(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.teal),
      ),
    );

    try {
      await _repository.completeBatch(batchId: batch.id);
      if (!context.mounted) return;
      Navigator.pop(context);
      _notifyChanged(context);
    } on PromoBonusException catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.completeBatchError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = batch.batchStatus;
    final badgeColors = _badgeColors(status);
    final hasBeneficiaries = batch.beneficiariesCount > 0;
    final isNewBatch = status == PromoBonusBatchStatus.newBatch;
    final isActiveBatch = status == PromoBonusBatchStatus.active;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0C1531),
              Color(0xFF0F1936),
              Color(0xFF0A0F24),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.promoBonusBatchNumber(batch.batchNumber),
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (isNewBatch) ...[
                  _StartBatchButton(
                    enabled: batch.canStartBatch,
                    onTap: () => _openStartBatch(context),
                  ),
                  SizedBox(width: 8.w),
                ] else if (isActiveBatch) ...[
                  _CompleteBatchButton(
                    onTap: () => _completeBatch(context),
                  ),
                  SizedBox(width: 8.w),
                ],
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: badgeColors.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: badgeColors.border),
                  ),
                  child: Text(
                    status.label,
                    style: TextStyle(
                      color: badgeColors.text,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (isNewBatch && !batch.canStartBatch) ...[
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  batch.startBatchBlockedReason,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.72),
                    fontSize: 10.sp,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            SizedBox(height: 10.h),
            _DateLine(
              label: AppStrings.promoBonusBatchStart,
              value: batch.displayStartAt,
            ),
            SizedBox(height: 4.h),
            _DateLine(
              label: AppStrings.promoBonusBatchEnd,
              value: batch.displayEndAt,
            ),
            if (batch.meetUrl != null && batch.meetUrl!.isNotEmpty) ...[
              SizedBox(height: 10.h),
              _MeetingLinkRow(url: batch.meetUrl!),
            ],
            SizedBox(height: 10.h),
            _BeneficiariesSection(
              count: batch.beneficiariesCount,
              onListTap: hasBeneficiaries
                  ? () => _openBeneficiariesList(context)
                  : null,
              onAddTap: isNewBatch
                  ? () => _openAddBeneficiary(context)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  _BatchBadgeColors _badgeColors(PromoBonusBatchStatus status) {
    return switch (status) {
      PromoBonusBatchStatus.newBatch => _BatchBadgeColors(
          background: const Color(0xFF1E3A8A).withValues(alpha: 0.45),
          border: const Color(0xFF93C5FD).withValues(alpha: 0.35),
          text: const Color(0xFF93C5FD),
        ),
      PromoBonusBatchStatus.active => _BatchBadgeColors(
          background: const Color(0xFF0B343F).withValues(alpha: 0.55),
          border: const Color(0xFF4ADE80).withValues(alpha: 0.35),
          text: const Color(0xFF4ADE80),
        ),
      PromoBonusBatchStatus.complete => _BatchBadgeColors(
          background: AppColors.white.withValues(alpha: 0.08),
          border: AppColors.white.withValues(alpha: 0.12),
          text: AppColors.white.withValues(alpha: 0.72),
        ),
    };
  }
}

class _BatchBadgeColors {
  const _BatchBadgeColors({
    required this.background,
    required this.border,
    required this.text,
  });

  final Color background;
  final Color border;
  final Color text;
}

class _StartBatchButton extends StatelessWidget {
  const _StartBatchButton({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = enabled
        ? _startGreen.withValues(alpha: 0.18)
        : AppColors.white.withValues(alpha: 0.04);
    final border = enabled
        ? _startGreen.withValues(alpha: 0.45)
        : AppColors.white.withValues(alpha: 0.1);
    final fg = enabled
        ? const Color(0xFF4ADE80)
        : AppColors.white.withValues(alpha: 0.35);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow_rounded, color: fg, size: 16.sp),
              SizedBox(width: 4.w),
              Text(
                AppStrings.startBatch,
                style: TextStyle(
                  color: fg,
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

class _CompleteBatchButton extends StatelessWidget {
  const _CompleteBatchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _completeBlue,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.white,
                size: 16.sp,
              ),
              SizedBox(width: 4.w),
              Text(
                AppStrings.completeBatch,
                style: TextStyle(
                  color: AppColors.white,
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

class _DateLine extends StatelessWidget {
  const _DateLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.55),
            fontSize: 11.sp,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.88),
              fontSize: 11.sp,
            ),
          ),
        ),
      ],
    );
  }
}

class _MeetingLinkRow extends StatelessWidget {
  const _MeetingLinkRow({required this.url});

  final String url;

  Future<void> _openMeetingLink(BuildContext context) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    }

    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.meetingLinkCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Text(
            AppStrings.promoBonusMeetingLink,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.55),
              fontSize: 10.5.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              url,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.82),
                fontSize: 10.5.sp,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Material(
            color: AppColors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8.r),
            child: InkWell(
              onTap: () => _openMeetingLink(context),
              borderRadius: BorderRadius.circular(8.r),
              child: SizedBox(
                width: 32.w,
                height: 32.w,
                child: Icon(
                  Icons.open_in_new_rounded,
                  color: AppColors.white.withValues(alpha: 0.75),
                  size: 16.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BeneficiariesSection extends StatelessWidget {
  const _BeneficiariesSection({
    required this.count,
    required this.onListTap,
    required this.onAddTap,
  });

  final int count;
  final VoidCallback? onListTap;
  final VoidCallback? onAddTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: PromoBonusUiStyles.beneficiarySectionDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onListTap,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  child: Row(
                    children: [
                      Container(
                        width: 28.w,
                        height: 28.w,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.groups_rounded,
                          color: AppColors.white.withValues(alpha: 0.55),
                          size: 16.sp,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        AppStrings.promoBonusBeneficiaries,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.88),
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (onAddTap != null) ...[
            _AddBeneficiaryChip(onTap: onAddTap!),
            SizedBox(width: 8.w),
          ],
          _BeneficiaryCountBadge(count: count),
        ],
      ),
    );
  }
}

class _BeneficiaryCountBadge extends StatelessWidget {
  const _BeneficiaryCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: PromoBonusUiStyles.addBeneficiaryBlue.withValues(alpha: 0.45),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: TextStyle(
          color: AppColors.white,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AddBeneficiaryChip extends StatelessWidget {
  const _AddBeneficiaryChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PromoBonusUiStyles.addBeneficiaryBlue.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: PromoBonusUiStyles.addBeneficiaryBlue.withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_add_alt_1_rounded,
                color: PromoBonusUiStyles.addBeneficiaryBlue,
                size: 14.sp,
              ),
              SizedBox(width: 4.w),
              Text(
                AppStrings.addBeneficiary,
                style: TextStyle(
                  color: PromoBonusUiStyles.addBeneficiaryBlue,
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
