import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/daily_posts_repository.dart';
import '../models/daily_post_share.dart';
import 'daily_post_confirm_share_dialog.dart';
import 'publishing_dialog_transition.dart';
import 'tasks_offers_dialog_shell.dart';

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
        return TasksOffersDialogShell(
          title: AppStrings.incompleteDailyPostsTitle,
          body: _loading
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.teal),
                  ),
                )
              : _error != null
                  ? _MessageBox(message: _error!, onRetry: _load)
                  : _shares.isEmpty
                      ? _MessageBox(message: AppStrings.noIncompleteShares)
                      : ListView.separated(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            14.w,
                            14.h,
                            14.w,
                            14.h,
                          ),
                          itemCount: _shares.length,
                          separatorBuilder: (_, _) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            return _IncompleteShareCard(
                              share: _shares[index],
                              onConfirm: () => _openConfirm(_shares[index]),
                            );
                          },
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
      decoration: tasksOffersTileDecoration(
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              SizedBox(width: 8.w),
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
                      Builder(
                        builder: (context) {
                          final isRtl =
                              Directionality.of(context) == TextDirection.rtl;
                          return Transform.rotate(
                            angle: isRtl ? -0.785398 : 0.785398,
                            child: Icon(
                              Icons.send_rounded,
                              color: AppColors.white,
                              size: 14.sp,
                            ),
                          );
                        },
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
            style: TextStyle(color: tasksOffersMutedText, fontSize: 13.sp),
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
