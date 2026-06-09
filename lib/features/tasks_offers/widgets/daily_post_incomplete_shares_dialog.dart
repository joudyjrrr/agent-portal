import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/daily_posts_repository.dart';
import '../models/daily_post_share.dart';
import 'daily_post_confirm_share_dialog.dart';
import 'publishing_dialog_transition.dart';

const Color _dialogBg = Color(0xFF0B1220);
const Color _headerBg = Color(0xFF101827);
const Color _cardBg = Color(0xFF121A2B);
const Color _mutedText = Color(0x8CFFFFFF);

Future<bool?> showDailyPostIncompleteSharesDialog(
  BuildContext context, {
  VoidCallback? onChanged,
}) {
  return showPublishingSlideDialog<bool>(
    context,
    child: DailyPostIncompleteSharesDialog(onChanged: onChanged),
  );
}

class DailyPostIncompleteSharesDialog extends StatefulWidget {
  const DailyPostIncompleteSharesDialog({super.key, this.onChanged});

  final VoidCallback? onChanged;

  @override
  State<DailyPostIncompleteSharesDialog> createState() =>
      _DailyPostIncompleteSharesDialogState();
}

class _DailyPostIncompleteSharesDialogState
    extends State<DailyPostIncompleteSharesDialog> {
  final _repository = DailyPostsRepository();
  bool _loading = true;
  String? _error;
  List<DailyPostShare> _shares = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final shares = await _repository.fetchActiveShares();
      if (!mounted) return;
      setState(() {
        _shares = shares;
        _loading = false;
      });
    } on DailyPostsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadIncompleteSharesError;
        _loading = false;
      });
    }
  }

  Future<void> _openConfirm(DailyPostShare share) async {
    final confirmed = await showDailyPostConfirmShareDialog(
      context,
      share: share,
    );
    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.shareConfirmedSuccess)),
      );
      widget.onChanged?.call();
      await _load();
      if (!mounted) return;
      if (_shares.isEmpty) {
        Navigator.pop(context, true);
      }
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
              constraints: BoxConstraints(maxWidth: 420.w, maxHeight: 0.82.sh),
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
                            AppStrings.incompleteDailyPostsTitle,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.white.withValues(alpha: 0.7),
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: _loading
                        ? Padding(
                            padding: EdgeInsets.symmetric(vertical: 48.h),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.teal,
                              ),
                            ),
                          )
                        : _error != null
                            ? _MessageBox(
                                message: _error!,
                                onRetry: _load,
                              )
                            : _shares.isEmpty
                                ? _MessageBox(
                                    message: AppStrings.noIncompleteShares,
                                  )
                                : ListView.separated(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                      14.w,
                                      14.h,
                                      14.w,
                                      14.h,
                                    ),
                                    itemCount: _shares.length,
                                    separatorBuilder: (_, _) =>
                                        SizedBox(height: 10.h),
                                    itemBuilder: (context, index) {
                                      return _IncompleteShareCard(
                                        share: _shares[index],
                                        onConfirm: () =>
                                            _openConfirm(_shares[index]),
                                      );
                                    },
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

class _IncompleteShareCard extends StatelessWidget {
  const _IncompleteShareCard({
    required this.share,
    required this.onConfirm,
  });

  final DailyPostShare share;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.requestDateLabel} ${share.displayRequestDate}',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.88),
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${AppStrings.requestTimeLabel} ${share.displayRequestedAt}',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.88),
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF422006).withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFFFBBF24).withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  AppStrings.submissionStatusPending,
                  style: TextStyle(
                    color: const Color(0xFFFBBF24),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onConfirm,
              borderRadius: BorderRadius.circular(12.r),
              child: Ink(
                decoration: BoxDecoration(
                  color: const Color(0xFF084D5E),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFF0E4465).withValues(alpha: 0.55),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 11.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Transform.rotate(
                        angle: -0.785398,
                        child: Icon(
                          Icons.send_rounded,
                          color: AppColors.white,
                          size: 14.sp,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        AppStrings.confirmShareAction,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 48.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: _mutedText, fontSize: 13.sp),
          ),
          if (onRetry != null) ...[
            SizedBox(height: 10.h),
            TextButton(onPressed: onRetry, child: Text(AppStrings.retry)),
          ],
        ],
      ),
    );
  }
}
