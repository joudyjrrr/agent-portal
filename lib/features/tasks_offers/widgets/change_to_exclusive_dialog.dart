import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../data/agent_requests_repository.dart';
import 'publishing_dialog_transition.dart';

const Color _gold = Color(0xFFD4AF37);
const Color _dialogBg = Color(0xFF0B1220);
const Color _panelBg = Color(0xFF101827);

Future<bool?> showChangeToExclusiveDialog(BuildContext context) {
  return showPublishingSlideDialog<bool>(
    context,
    child: const ChangeToExclusiveDialog(),
  );
}

class ChangeToExclusiveDialog extends StatefulWidget {
  const ChangeToExclusiveDialog({
    super.key,
    this.embedded = false,
    this.onClose,
    this.agreementSectionKey,
  });

  final bool embedded;
  final VoidCallback? onClose;
  final GlobalKey? agreementSectionKey;

  @override
  State<ChangeToExclusiveDialog> createState() => _ChangeToExclusiveDialogState();
}

class _ChangeToExclusiveDialogState extends State<ChangeToExclusiveDialog> {
  final _repository = AgentRequestsRepository();
  bool _agreed = false;
  bool _submitting = false;
  String? _error;

  void _closeDialog([bool? result]) {
    if (widget.onClose != null) {
      widget.onClose!();
      return;
    }
    Navigator.pop(context, result);
  }

  Future<void> _submit() async {
    if (!_agreed || _submitting) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _repository.submitChangeToExclusive();
      await AppSession.instance.ensureAuthCheck(forceRefresh: true);
      if (!mounted) return;
      _closeDialog(true);
    } on AgentRequestException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.exclusiveRequestError;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final content = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 420.w, maxHeight: 0.88.sh),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed:
                          _submitting ? null : () => _closeDialog(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.workspace_premium_rounded,
                        color: _gold, size: 22.sp),
                    SizedBox(width: 6.w),
                    Text(
                      AppStrings.exclusiveAgencyTitle,
                      style: TextStyle(
                        color: _gold,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(width: 48.w),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  AppStrings.startExclusiveJourney,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: _panelBg,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppStrings.exclusiveIntroText,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.82),
                            fontSize: 12.sp,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _BenefitRow(text: AppStrings.exclusiveBenefit1),
                        _BenefitRow(text: AppStrings.exclusiveBenefit2),
                        _BenefitRow(text: AppStrings.exclusiveBenefit3),
                        _BenefitRow(text: AppStrings.exclusiveBenefit4),
                        SizedBox(height: 12.h),
                        Text(
                          AppStrings.exclusiveClosingText,
                          style: TextStyle(
                            color: _gold.withValues(alpha: 0.92),
                            fontSize: 12.sp,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: KeyedSubtree(
                  key: widget.agreementSectionKey,
                  child: Material(
                    color: AppColors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12.r),
                    child: InkWell(
                      onTap: _submitting
                          ? null
                          : () => setState(() => _agreed = !_agreed),
                      borderRadius: BorderRadius.circular(12.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: Checkbox(
                                value: _agreed,
                                onChanged: _submitting
                                    ? null
                                    : (value) => setState(
                                          () => _agreed = value ?? false,
                                        ),
                                activeColor: _gold,
                                checkColor: Colors.black,
                                side: BorderSide(
                                  color:
                                      AppColors.white.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                AppStrings.exclusiveCommitment,
                                style: TextStyle(
                                  color:
                                      AppColors.white.withValues(alpha: 0.82),
                                  fontSize: 11.sp,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                SizedBox(height: 8.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.accentRed,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                child: FilledButton(
                  onPressed: (_agreed && !_submitting) ? _submit : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _gold,
                    disabledBackgroundColor: _gold.withValues(alpha: 0.35),
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: _submitting
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : Text(
                          AppStrings.confirm,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );

        return Directionality(
          textDirection: LocaleController.instance.textDirection,
          child: widget.embedded
              ? Material(
                  color: _dialogBg,
                  borderRadius: BorderRadius.circular(20.r),
                  clipBehavior: Clip.antiAlias,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: content,
                  ),
                )
              : Dialog(
                  backgroundColor: _dialogBg,
                  insetPadding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                    side: BorderSide(
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: content,
                ),
        );
      },
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.workspace_premium_rounded,
              color: _gold, size: 14.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.82),
                fontSize: 11.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
