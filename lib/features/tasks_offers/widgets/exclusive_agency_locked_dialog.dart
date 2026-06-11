import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import 'change_to_exclusive_dialog.dart';
import 'publishing_dialog_transition.dart';

const Color _gold = Color(0xFFD4AF37);

Future<void> showExclusiveAgencyLockedDialog(
  BuildContext context, {
  VoidCallback? onUpgrade,
}) {
  return showPublishingSlideDialog<void>(
    context,
    child: _ExclusiveAgencyLockedDialog(onUpgrade: onUpgrade),
  );
}

class _ExclusiveAgencyLockedDialog extends StatelessWidget {
  const _ExclusiveAgencyLockedDialog({this.onUpgrade});

  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Directionality(
          textDirection: LocaleController.instance.textDirection,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
            child: Container(
              constraints: BoxConstraints(maxWidth: 360.w),
              decoration: appProfileDialogDecoration(
                borderRadius: BorderRadius.circular(20.r),
              ),
              padding: EdgeInsetsDirectional.fromSTEB(20.w, 24.h, 20.w, 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_rounded, color: _gold, size: 36.sp),
                  SizedBox(height: 14.h),
                  Text(
                    AppStrings.exclusiveOnlyTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _gold,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        if (onUpgrade != null) {
                          onUpgrade!();
                        } else {
                          showChangeToExclusiveDialog(context);
                        }
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Ink(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border:
                              Border.all(color: _gold.withValues(alpha: 0.55)),
                          boxShadow: [
                            BoxShadow(
                              color: _gold.withValues(alpha: 0.15),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.workspace_premium_rounded,
                                color: _gold, size: 16.sp),
                            SizedBox(width: 6.w),
                            Text(
                              AppStrings.switchToExclusiveAgency,
                              style: TextStyle(
                                color: _gold,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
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
