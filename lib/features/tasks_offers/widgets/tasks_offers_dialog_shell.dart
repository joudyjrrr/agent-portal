import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';

const Color tasksOffersFieldBg = Color(0xFF121A2B);
const Color tasksOffersInputBg = Color(0xFF1A3058);
const Color tasksOffersUrlBoxBg = Color(0x667F1D1D);
const Color tasksOffersMutedText = Color(0x8CFFFFFF);

Future<T?> showTasksOffersSlideDialog<T>(
  BuildContext context, {
  required Widget child,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final slide = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );

      return SlideTransition(
        position: slide,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

class TasksOffersDialogShell extends StatelessWidget {
  const TasksOffersDialogShell({
    super.key,
    required this.title,
    required this.body,
    this.onClose,
    this.closeEnabled = true,
    this.maxWidth,
    this.maxHeight,
    this.fitContent = false,
    this.footer,
    this.headerTrailing,
    this.embedded = false,
  });

  final String title;
  final Widget body;
  final VoidCallback? onClose;
  final bool closeEnabled;
  final double? maxWidth;
  final double? maxHeight;
  final bool fitContent;
  final Widget? footer;
  final Widget? headerTrailing;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final shell = Container(
      constraints: fitContent
          ? BoxConstraints(maxWidth: maxWidth ?? 420.w)
          : BoxConstraints(
              maxWidth: maxWidth ?? 420.w,
              maxHeight: maxHeight ?? 0.82.sh,
            ),
      decoration: appProfileDialogDecoration(
        borderRadius: BorderRadius.circular(20.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TasksOffersDialogHeader(
            title: title,
            onClose: onClose ?? () => Navigator.pop(context),
            closeEnabled: closeEnabled,
            trailing: headerTrailing,
          ),
          if (fitContent) body else Flexible(child: body),
          if (footer != null) footer!,
        ],
      ),
    );

    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Directionality(
          textDirection: LocaleController.instance.textDirection,
          child: embedded
              ? shell
              : Dialog(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  insetPadding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                  alignment: AlignmentDirectional.center,
                  child: shell,
                ),
        );
      },
    );
  }
}

class TasksOffersDialogHeader extends StatelessWidget {
  const TasksOffersDialogHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.closeEnabled = true,
    this.trailing,
  });

  final String title;
  final VoidCallback onClose;
  final bool closeEnabled;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(8.w, 4.h, 14.w, 12.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: closeEnabled ? onClose : null,
            icon: Icon(
              Icons.close_rounded,
              color: AppColors.white.withValues(alpha: 0.7),
              size: 20.sp,
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

BoxDecoration tasksOffersTileDecoration({BorderRadius? borderRadius}) =>
    appProfileTileDecoration(borderRadius: borderRadius);
