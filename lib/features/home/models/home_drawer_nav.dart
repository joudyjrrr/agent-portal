import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/session/auth_check.dart';

class HomeDrawerNavItem {
  HomeDrawerNavItem({
    required this.pageIndex,
    required this.icon,
    required this.localizedTitle,
    required this.isVisible,
  });

  final int pageIndex;
  final IconData icon;
  final String Function() localizedTitle;
  final bool Function(AuthCheck auth) isVisible;

  String get title => localizedTitle();
  String get shortTitle => HomeDrawerNav.shortTitleFor(pageIndex);
}

abstract final class HomePageIndex {
  static const dashboard = 0;
  static const clients = 1;
  static const commissions = 2;
  static const stagesPath = 3;
  static const subAgents = 4;
  static const referralTransfer = 5;
  static const financialOperations = 6;
  static const tasksOffers = 7;
  static const promotionalBonus = 8;
}

abstract final class HomeDrawerNav {
  static final items = <HomeDrawerNavItem>[
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.dashboard,
      icon: Icons.home_rounded,
      localizedTitle: () => AppStrings.dashboard,
      isVisible: _alwaysVisible,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.clients,
      icon: Icons.groups_rounded,
      localizedTitle: () => AppStrings.clients,
      isVisible: _alwaysVisible,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.commissions,
      icon: Icons.bar_chart_rounded,
      localizedTitle: () => AppStrings.commissions,
      isVisible: _alwaysVisible,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.stagesPath,
      icon: Icons.account_circle_outlined,
      localizedTitle: () => AppStrings.stagesPath,
      isVisible: _alwaysVisible,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.subAgents,
      icon: Icons.hub_rounded,
      localizedTitle: () => AppStrings.subAgents,
      isVisible: _showSubAgents,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.referralTransfer,
      icon: Icons.schedule_rounded,
      localizedTitle: () => AppStrings.referralTransfer,
      isVisible: _alwaysVisible,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.financialOperations,
      icon: Icons.receipt_long_rounded,
      localizedTitle: () => AppStrings.financialOperations,
      isVisible: _alwaysVisible,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.tasksOffers,
      icon: Icons.assignment_rounded,
      localizedTitle: () => AppStrings.tasksOffers,
      isVisible: _showTasksOffers,
    ),
    HomeDrawerNavItem(
      pageIndex: HomePageIndex.promotionalBonus,
      icon: Icons.card_giftcard_rounded,
      localizedTitle: () => AppStrings.promotionalBonus,
      isVisible: _showPromotionalBonus,
    ),
  ];

  static String shortTitleFor(int pageIndex) {
    return switch (pageIndex) {
      HomePageIndex.dashboard => AppStrings.navHome,
      HomePageIndex.clients => AppStrings.clients,
      HomePageIndex.commissions => AppStrings.commissions,
      HomePageIndex.stagesPath => AppStrings.navStages,
      HomePageIndex.subAgents => AppStrings.navSubAgents,
      HomePageIndex.referralTransfer => AppStrings.navReferral,
      HomePageIndex.financialOperations => AppStrings.navFinance,
      HomePageIndex.tasksOffers => AppStrings.navTasks,
      HomePageIndex.promotionalBonus => AppStrings.navBonus,
      _ => AppStrings.dashboard,
    };
  }

  static bool _alwaysVisible(AuthCheck auth) => true;

  static bool _showSubAgents(AuthCheck auth) => auth.showSubAgents;

  static bool _showTasksOffers(AuthCheck auth) => auth.showTasksOffers;

  static bool _showPromotionalBonus(AuthCheck auth) =>
      auth.showPromotionalBonus;

  static List<HomeDrawerNavItem> visibleItems(AuthCheck? auth) {
    if (auth == null) {
      return items
          .where(
            (item) =>
                item.pageIndex != HomePageIndex.subAgents &&
                item.pageIndex != HomePageIndex.promotionalBonus,
          )
          .toList();
    }

    return items.where((item) => item.isVisible(auth)).toList();
  }

  static bool isPageVisible(int pageIndex, AuthCheck auth) {
    for (final item in items) {
      if (item.pageIndex == pageIndex) {
        return item.isVisible(auth);
      }
    }
    return false;
  }
}
