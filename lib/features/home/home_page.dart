import 'package:flutter/material.dart';

import '../../core/locale/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/app_drawer.dart';
import 'widgets/dashboard_body.dart';
import 'widgets/home_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.navyDark,
          drawer: const AppDrawer(),
          body: Builder(
            builder: (context) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeBar(
                    onMenuTap: () => Scaffold.of(context).openDrawer(),
                  ),
                  const Expanded(child: DashboardBody()),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
