import 'package:flutter/material.dart';

import '../../core/locale/app_strings.dart';
import '../../core/locale/locale_controller.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_colors.dart';
import '../clients/widgets/clients_body.dart';
import '../commissions/widgets/commissions_body.dart';
import '../financial_operations/widgets/financial_operations_body.dart';
import '../referral_transfer/widgets/referral_transfer_body.dart';
import '../sub_agents/widgets/sub_agents_body.dart';
import '../promotional_bonus/widgets/promo_bonus_body.dart';
import '../stages_path/widgets/stages_path_body.dart';
import '../tasks_offers/widgets/tasks_offers_body.dart';
import 'data/general_tour_controller.dart';
import 'models/home_drawer_nav.dart';
import 'widgets/app_drawer.dart';
import 'widgets/dashboard_body.dart';
import 'widgets/general_tour_overlay.dart';
import 'widgets/home_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final _dashboardDrawerKey = GlobalKey();
  final _generalTourController = GeneralTourController.instance;
  OverlayEntry? _generalTourOverlay;

  @override
  void initState() {
    super.initState();
    _loadAuthCheck();
    _generalTourController.addListener(_onGeneralTourChanged);
  }

  Future<void> _loadAuthCheck() async {
    try {
      final auth = await AppSession.instance.ensureAuthCheck();
      if (!mounted) return;
      setState(() {
        if (!HomeDrawerNav.isPageVisible(_selectedIndex, auth)) {
          _selectedIndex = HomePageIndex.dashboard;
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _generalTourController.removeListener(_onGeneralTourChanged);
    _removeGeneralTourOverlay();
    super.dispose();
  }

  void _onGeneralTourChanged() {
    if (!mounted) return;

    if (!_generalTourController.active) {
      _removeGeneralTourOverlay();
      return;
    }

    Navigator.of(context).maybePop();

    final pageIndex = _generalTourController.currentPageIndex;
    if (_selectedIndex != pageIndex) {
      setState(() => _selectedIndex = pageIndex);
    } else {
      setState(() {});
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncGeneralTourOverlay();
    });
  }

  void _syncGeneralTourOverlay() {
    if (!_generalTourController.active) {
      _removeGeneralTourOverlay();
      return;
    }

    _removeGeneralTourOverlay();
    final overlay = Overlay.of(context);
    _generalTourOverlay = OverlayEntry(
      builder: (context) => ListenableBuilder(
        listenable: _generalTourController,
        builder: (context, _) => GeneralTourOverlay(
          controller: _generalTourController,
        ),
      ),
    );
    overlay.insert(_generalTourOverlay!);
  }

  void _removeGeneralTourOverlay() {
    _generalTourOverlay?.remove();
    _generalTourOverlay = null;
  }

  Widget _bodyForIndex(int index, BuildContext scaffoldContext) {
    return switch (index) {
      0 => DashboardBody(
          onCloseDrawer: () => Navigator.of(scaffoldContext).maybePop(),
        ),
      1 => const ClientsBody(),
      2 => const CommissionsBody(),
      3 => const StagesPathBody(),
      4 => const SubAgentsBody(),
      5 => const ReferralTransferBody(),
      6 => const FinancialOperationsBody(),
      7 => const TasksOffersBody(),
      8 => const PromotionalBonusBody(),
      _ => _ComingSoonBody(),
    };
  }

  String _titleForIndex(int index) {
    return switch (index) {
      1 => AppStrings.clients,
      2 => AppStrings.commissions,
      3 => AppStrings.stagesPath,
      4 => AppStrings.subAgents,
      5 => AppStrings.referralTransfer,
      6 => AppStrings.financialOperations,
      7 => AppStrings.tasksOffers,
      8 => AppStrings.promotionalBonus,
      _ => AppStrings.dashboard,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.navyDark,
          drawer: AppDrawer(
            key: ValueKey(LocaleController.instance.locale.languageCode),
            selectedIndex: _selectedIndex,
            dashboardItemKey: _dashboardDrawerKey,
            onItemSelected: (index) {
              if (_generalTourController.active) return;
              setState(() => _selectedIndex = index);
            },
          ),
          body: Builder(
            builder: (context) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeBar(
                    title: _selectedIndex == 0
                        ? null
                        : _titleForIndex(_selectedIndex),
                    onMenuTap: () => Scaffold.of(context).openDrawer(),
                  ),
                  Expanded(child: _bodyForIndex(_selectedIndex, context)),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _ComingSoonBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppStrings.comingSoon,
        style: TextStyle(
          color: AppColors.white.withValues(alpha: 0.55),
          fontSize: 16,
        ),
      ),
    );
  }
}
