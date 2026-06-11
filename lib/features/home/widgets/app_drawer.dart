import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../models/home_drawer_nav.dart';

const double _kDrawerWidth = 248;
const double _kDrawerRadius = 20;
const double _kDrawerIconSize = 18;
const double _kDrawerLogoHeight = 24;

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.dashboardItemKey,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final GlobalKey? dashboardItemKey;

  static const _dashboardPageIndex = HomePageIndex.dashboard;

  @override
  Widget build(BuildContext context) {
    final drawerRadius = BorderRadiusDirectional.only(
      topEnd: Radius.circular(_kDrawerRadius.r),
      bottomEnd: Radius.circular(_kDrawerRadius.r),
    ).resolve(Directionality.of(context));

    final auth = AppSession.instance.authCheck;
    final navItems = HomeDrawerNav.visibleItems(auth);

    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Drawer(
          width: _kDrawerWidth.w,
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: drawerRadius,
          ),
          child: ClipRRect(
            borderRadius: drawerRadius,
            child: DecoratedBox(
              decoration: appCardDecoration(
                borderRadius: drawerRadius,
              ).copyWith(
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.07),
                    blurRadius: 18,
                    offset: const Offset(0, 2),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 72.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.white.withValues(alpha: 0.06),
                            AppColors.white.withValues(alpha: 0.01),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            14.w,
                            12.h,
                            14.w,
                            16.h,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Image.asset(
                              AppAssets.inzoLogo,
                              height: _kDrawerLogoHeight.h,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            children: [
                              for (var i = 0; i < navItems.length; i++) ...[
                                if (i > 0) SizedBox(height: 6.h),
                                KeyedSubtree(
                                  key: navItems[i].pageIndex == _dashboardPageIndex
                                      ? dashboardItemKey
                                      : null,
                                  child: _DrawerTile(
                                    icon: navItems[i].icon,
                                    title: navItems[i].title,
                                    isSelected:
                                        selectedIndex == navItems[i].pageIndex,
                                    onTap: () {
                                      onItemSelected(navItems[i].pageIndex);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              ],
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                  6.w,
                                  12.h,
                                  6.w,
                                  16.h,
                                ),
                                child: Divider(
                                  color: AppColors.white.withValues(alpha: 0.08),
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        splashColor: AppColors.white.withValues(alpha: 0.06),
        highlightColor: AppColors.white.withValues(alpha: 0.03),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.white.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            border: isSelected
                ? Border.all(
                    color: AppColors.white.withValues(alpha: 0.08),
                  )
                : null,
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                if (isSelected)
                  Container(
                    width: 3.w,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadiusDirectional.horizontal(
                        start: Radius.circular(3.r),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.only(start: 10.w, end: 6.w),
                  child: Icon(
                    icon,
                    color: AppColors.white.withValues(
                      alpha: isSelected ? 1 : 0.88,
                    ),
                    size: _kDrawerIconSize.sp,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 11.h,
                      horizontal: 8.w,
                    ),
                    child: Text(
                      title,
                      textAlign: TextAlign.start,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.white.withValues(
                          alpha: isSelected ? 1 : 0.88,
                        ),
                        fontSize: 13.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
