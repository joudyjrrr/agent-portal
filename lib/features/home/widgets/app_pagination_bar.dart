import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';

const List<int> kDefaultPerPageOptions = [12, 24, 36, 48, 60];

int resolvePaginationLastPage({
  required int lastPage,
  required int perPage,
  int total = 0,
}) {
  if (lastPage > 0) return lastPage;
  if (total <= 0) return 1;
  final effectivePerPage = perPage <= 0 ? kDefaultPerPageOptions[1] : perPage;
  return ((total - 1) ~/ effectivePerPage) + 1;
}

class AppPaginationBar extends StatelessWidget {
  const AppPaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.onPrevious,
    required this.onNext,
    this.perPageOptions = kDefaultPerPageOptions,
    this.onPerPageChanged,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final List<int> perPageOptions;
  final ValueChanged<int>? onPerPageChanged;

  @override
  Widget build(BuildContext context) {
    final canGoBack = currentPage > 1;
    final canGoForward = currentPage < lastPage;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _SmallPagerButton(
            icon: Icons.arrow_back_rounded,
            enabled: canGoBack,
            onTap: onPrevious,
          ),
          SizedBox(width: 8.w),
          _SmallPagerButton(
            icon: Icons.arrow_forward_rounded,
            enabled: canGoForward,
            onTap: onNext,
          ),
          SizedBox(width: 8.w),
          Text(
            'of $lastPage',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 42.w,
            height: 28.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.navyDark,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.4)),
            ),
            child: Text(
              '$currentPage',
              style: TextStyle(color: AppColors.white, fontSize: 12.sp),
            ),
          ),
          const Spacer(),
          if (onPerPageChanged != null)
            PopupMenuButton<int>(
              tooltip: '',
              initialValue: perPage,
              color: AppColors.navyDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
                side: BorderSide(color: AppColors.white.withValues(alpha: 0.12)),
              ),
              onSelected: onPerPageChanged,
              itemBuilder: (context) => perPageOptions
                  .map(
                    (option) => PopupMenuItem<int>(
                      value: option,
                      child: Text(
                        '$option',
                        style: TextStyle(
                          color: option == perPage
                              ? AppColors.teal
                              : AppColors.white,
                          fontSize: 12.sp,
                          fontWeight: option == perPage
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$perPage',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.white.withValues(alpha: 0.65),
                    size: 18.sp,
                  ),
                ],
              ),
            )
          else ...[
            Text(
              '$perPage',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 6.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.white.withValues(alpha: 0.65),
              size: 18.sp,
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallPagerButton extends StatelessWidget {
  const _SmallPagerButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(
            color: const Color(0xFF243B7A).withValues(alpha: enabled ? 1 : 0.7),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            color: AppColors.white.withValues(alpha: enabled ? 1 : 0.55),
            size: 18.sp,
          ),
        ),
      ),
    );
  }
}

class ScrollPaginationFooter extends StatelessWidget {
  const ScrollPaginationFooter({
    super.key,
    required this.pagination,
  });

  final Widget pagination;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(0, 12.h, 0, 8.h),
      child: pagination,
    );
  }
}

/// Pins pagination at the bottom when content is short; keeps it at the end of
/// the scroll when content fills the page.
class AdaptivePaginationScrollView extends StatelessWidget {
  const AdaptivePaginationScrollView({
    super.key,
    required this.padding,
    required this.content,
    required this.pagination,
    this.onRefresh,
  });

  final EdgeInsetsGeometry padding;
  final Widget content;
  final Widget pagination;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scrollChild = ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              ScrollPaginationFooter(pagination: pagination),
            ],
          ),
        );

        final scrollView = SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: scrollChild,
        );

        if (onRefresh == null) return scrollView;

        return RefreshIndicator(
          color: AppColors.teal,
          backgroundColor: AppColors.navy,
          onRefresh: onRefresh!,
          child: scrollView,
        );
      },
    );
  }
}
