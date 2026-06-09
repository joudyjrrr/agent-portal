import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';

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

  static const _icons = [
    Icons.grid_view_rounded,
    Icons.groups_rounded,
    Icons.bar_chart_rounded,
    Icons.account_circle_outlined,
    Icons.hub_rounded,
    Icons.schedule_rounded,
    Icons.receipt_long_rounded,
    Icons.assignment_rounded,
    Icons.card_giftcard_rounded,
  ];

  List<String> get _titles => [
        AppStrings.dashboard,
        AppStrings.clients,
        AppStrings.commissions,
        AppStrings.stagesPath,
        AppStrings.subAgents,
        AppStrings.referralTransfer,
        AppStrings.financialOperations,
        AppStrings.tasksOffers,
        AppStrings.promotionalBonus,
      ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Drawer(
          backgroundColor: AppColors.navyDark,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.only(
              topEnd: Radius.circular(24),
              bottomEnd: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
                  child: Row(
                    children: [
                      Image.asset(AppAssets.inzoLogo, height: 32),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.code_rounded,
                          color: AppColors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (var i = 0; i < _icons.length; i++) ...[
                        if (i > 0) const SizedBox(height: 4),
                        KeyedSubtree(
                          key: i == 0 ? dashboardItemKey : null,
                          child: _DrawerTile(
                            icon: _icons[i],
                            title: _titles[i],
                            isSelected: selectedIndex == i,
                            onTap: () {
                              onItemSelected(i);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                      Padding(
                        padding:
                            const EdgeInsetsDirectional.fromSTEB(8, 16, 8, 24),
                        child: Divider(
                          color: AppColors.white.withValues(alpha: 0.12),
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                if (isSelected)
                  Container(
                    width: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadiusDirectional.horizontal(
                        start: Radius.circular(4),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
                  child: Icon(icon, color: AppColors.white, size: 22),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    child: Text(
                      title,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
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
