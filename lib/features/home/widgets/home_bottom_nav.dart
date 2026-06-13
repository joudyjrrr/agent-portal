import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../data/general_tour_anchors.dart';
import '../models/home_drawer_nav.dart';

const double _kNavRadius = 16;
const double _kNavOuterH = 16;
const double _kNavOuterBottom = 8;
const double _kNavIconSize = 17;
const double _kHomeIconSize = 20;
const double _kHomeBoxSize = 34;

BoxDecoration _bottomNavDecoration() {
  return appCardDecoration(
    borderRadius: BorderRadius.circular(_kNavRadius),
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
  );
}

Widget _bottomNavSheen() {
  return Positioned(
    top: 0,
    left: 0,
    right: 0,
    height: 34,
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
  );
}
class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.enabled = true,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final auth = AppSession.instance.authCheck;
        final navItems = HomeDrawerNav.visibleItems(auth);
        final homeItem = navItems.firstWhere(
          (item) => item.pageIndex == HomePageIndex.dashboard,
          orElse: () => HomeDrawerNav.items.first,
        );
        final layout = HomeDrawerNav.bottomNavLayout(auth);
        final leftItems = layout.leftItems;
        final rightItems = layout.rightItems;
        final moreItems = layout.moreItems;
        final moreSelected = moreItems.any(
          (item) => item.pageIndex == selectedIndex,
        );
        final showMoreOnRight = rightItems.length < HomeDrawerNav.maxBottomNavSideSlots;

        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            _kNavOuterH,
            0,
            _kNavOuterH,
            _kNavOuterBottom,
          ),
          child: SafeArea(
            top: false,
            child: DecoratedBox(
              decoration: _bottomNavDecoration(),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_kNavRadius),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    _bottomNavSheen(),
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(4, 6, 4, 6),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  for (final item in leftItems)
                                    Expanded(
                                      child: _BottomNavItem(
                                        icon: item.icon,
                                        label: item.shortTitle,
                                        isSelected:
                                            selectedIndex == item.pageIndex,
                                        enabled: enabled,
                                        onTap: () =>
                                            onItemSelected(item.pageIndex),
                                      ),
                                    ),
                                  if (layout.hasMore && !showMoreOnRight)
                                    Expanded(
                                      child: _MoreBottomNavItem(
                                        isSelected: moreSelected,
                                        enabled: enabled,
                                        moreItems: moreItems,
                                        selectedIndex: selectedIndex,
                                        onItemSelected: onItemSelected,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            _CenterHomeNavItem(
                              key: GeneralTourAnchors.bottomNavDashboard,
                              label: homeItem.shortTitle,
                              isSelected:
                                  selectedIndex == HomePageIndex.dashboard,
                              enabled: enabled,
                              onTap: () =>
                                  onItemSelected(HomePageIndex.dashboard),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  for (final item in rightItems)
                                    Expanded(
                                      child: _BottomNavItem(
                                        icon: item.icon,
                                        label: item.shortTitle,
                                        isSelected:
                                            selectedIndex == item.pageIndex,
                                        enabled: enabled,
                                        onTap: () =>
                                            onItemSelected(item.pageIndex),
                                      ),
                                    ),
                                  if (layout.hasMore && showMoreOnRight)
                                    Expanded(
                                      child: _MoreBottomNavItem(
                                        isSelected: moreSelected,
                                        enabled: enabled,
                                        moreItems: moreItems,
                                        selectedIndex: selectedIndex,
                                        onItemSelected: onItemSelected,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MoreBottomNavItem extends StatelessWidget {
  const _MoreBottomNavItem({
    required this.isSelected,
    required this.enabled,
    required this.moreItems,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final bool isSelected;
  final bool enabled;
  final List<HomeDrawerNavItem> moreItems;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  void _showMoreMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            _kNavOuterH,
            0,
            _kNavOuterH,
            _kNavOuterBottom + 56,
          ),
          child: SafeArea(
            top: false,
            child: DecoratedBox(
              decoration: _bottomNavDecoration(),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_kNavRadius),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    _bottomNavSheen(),
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(4, 6, 4, 6),
                      child: Row(
                        children: [
                          for (final item in moreItems)
                            Expanded(
                              child: _BottomNavItem(
                                icon: item.icon,
                                label: item.shortTitle,
                                isSelected: selectedIndex == item.pageIndex,
                                enabled: enabled,
                                onTap: () {
                                  Navigator.pop(sheetContext);
                                  onItemSelected(item.pageIndex);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _BottomNavItem(
      icon: Icons.grid_view_rounded,
      label: AppStrings.navMore,
      isSelected: isSelected,
      enabled: enabled,
      onTap: () => _showMoreMenu(context),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.teal;
    final inactiveColor = AppColors.white.withValues(alpha: 0.45);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        splashColor: AppColors.white.withValues(alpha: 0.06),
        highlightColor: AppColors.white.withValues(alpha: 0.03),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: _kNavIconSize,
                color: isSelected ? activeColor : inactiveColor,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.white.withValues(alpha: 0.92)
                      : AppColors.white.withValues(alpha: 0.42),
                  fontSize: 8.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterHomeNavItem extends StatelessWidget {
  const _CenterHomeNavItem({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.teal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          splashColor: AppColors.white.withValues(alpha: 0.06),
          highlightColor: AppColors.white.withValues(alpha: 0.03),
          child: SizedBox(
            width: 46,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _kHomeBoxSize,
                  height: _kHomeBoxSize,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? activeColor.withValues(alpha: 0.14)
                        : AppColors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? activeColor.withValues(alpha: 0.55)
                          : AppColors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.home_rounded,
                    size: _kHomeIconSize,
                    color: isSelected
                        ? activeColor
                        : AppColors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.white.withValues(alpha: 0.95)
                        : AppColors.white.withValues(alpha: 0.42),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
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
