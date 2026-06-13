import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/tiers/agent_tier.dart';
import '../../../core/tiers/agent_tier_service.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../tasks_offers/widgets/change_to_exclusive_dialog.dart';
import '../data/general_tour_anchors.dart';
import '../data/dashboard_tour_repository.dart';
import '../data/salary_repository.dart';
import '../data/statistics_repository.dart';
import '../models/agent_salary.dart';
import '../models/trading_statistics.dart';
import 'timeline_stats_section.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);
final Color _barBg = AppColors.white.withValues(alpha: 0.12);
const Color _gold = Color(0xFFD4AF37);

enum _DashboardTourMode { none, normal, exclusive }

class DashboardBody extends StatefulWidget {
  const DashboardBody({super.key});

  @override
  State<DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<DashboardBody> {
  final _salaryRepository = SalaryRepository();
  final _statisticsRepository = StatisticsRepository();
  final _tourRepository = DashboardTourRepository();
  final _pageKey = GlobalKey();
  final _salaryCardKey = GlobalKey();
  final _lotBonusKey = GlobalKey();
  final _agentRankCardKey = GlobalKey();
  final _exclusiveConversionKey = GlobalKey();
  final _customersAccountsKey = GlobalKey();
  final _chartsKey = GlobalKey();

  OverlayEntry? _tourOverlay;
  bool _tourLoading = false;
  int _agentRankId = 0;
  _DashboardTourMode _tourMode = _DashboardTourMode.none;
  bool _includeExclusiveConversionStep = false;
  AgentSalary? _loadedSalary;
  AgencyRankCardData? _loadedRankCard;

  bool get _canShowTour => _tourMode != _DashboardTourMode.none;

  bool get _showExclusiveConversionCta =>
      _agentRankId >= 2 && _agentRankId <= 5;

  bool get _showSalaryPerformanceSection => _agentRankId != 6;

  late final Future<
      ({
        AgentSalary salary,
        TradingStatistics stats,
        AgencyRankCardData rankCard,
      })> _dashboardFuture = _loadDashboard();

  Future<
      ({
        AgentSalary salary,
        TradingStatistics stats,
        AgencyRankCardData rankCard,
      })> _loadDashboard() async {
    final authCheck = await AppSession.instance.ensureAuthCheck();
    if (mounted) {
      setState(() => _updateTourAccess(authCheck.agentRankId));
    }

    final results = await Future.wait([
      _salaryRepository.fetchSalary(),
      _statisticsRepository.fetchStatistics(),
      AgentTierService.instance.ensureLoaded(),
    ]);

    final salary = results[0] as AgentSalary;
    final stats = results[1] as TradingStatistics;
    final rankCard = await AgentTierService.instance.buildRankCardData(
      agentRankId: authCheck.agentRankId,
      agencyName: authCheck.agencyName,
      stats: stats,
    );

    return (salary: salary, stats: stats, rankCard: rankCard);
  }

  void _updateTourAccess(int agentRankId) {
    _agentRankId = agentRankId;
    if (agentRankId > 7) {
      _tourMode = _DashboardTourMode.exclusive;
      _includeExclusiveConversionStep = false;
    } else if (agentRankId >= 2 && agentRankId <= 6) {
      _tourMode = _DashboardTourMode.normal;
      _includeExclusiveConversionStep = agentRankId <= 5;
    } else {
      _tourMode = _DashboardTourMode.none;
      _includeExclusiveConversionStep = false;
    }
  }

  @override
  void dispose() {
    _closeTourOverlay();
    super.dispose();
  }

  List<ClientsTourTarget> _tourTargets(ClientsTourContent content) {
    final order = switch (_tourMode) {
      _DashboardTourMode.exclusive => const [
          'sidebarDashboard',
          'agentRankCard',
          'salaryCard',
          'lotBonus',
          'customersAccounts',
          'charts',
        ],
      _DashboardTourMode.normal => [
          'sidebarDashboard',
          'agentRankCard',
          if (_includeExclusiveConversionStep) 'exclusiveConversion',
          'customersAccounts',
          'charts',
        ],
      _DashboardTourMode.none => const <String>[],
    };

    final targets = <ClientsTourTarget>[];
    for (final id in order) {
      if (content[id] == null) continue;
      if (_agentRankId == 6 &&
          (id == 'salaryCard' || id == 'lotBonus')) {
        continue;
      }
      final key = switch (id) {
        'sidebarDashboard' => _pageKey,
        'salaryCard' => _salaryCardKey,
        'lotBonus' => _lotBonusKey,
        'agentRankCard' => _agentRankCardKey,
        'exclusiveConversion' => _exclusiveConversionKey,
        'customersAccounts' => _customersAccountsKey,
        'charts' => _chartsKey,
        _ => null,
      };
      if (key == null) continue;
      targets.add(
        ClientsTourTarget(
          id: id,
          key: key,
          padding: id == 'sidebarDashboard' ? 0 : 8,
          fullPage: id == 'sidebarDashboard',
        ),
      );
    }
    return targets;
  }

  void _closeTourOverlay() {
    _tourOverlay?.remove();
    _tourOverlay = null;
  }

  Future<void> _startTour() async {
    if (_tourLoading || !_canShowTour) return;

    setState(() => _tourLoading = true);
    try {
      final rankName = _loadedRankCard?.currentRankName ?? '';
      final targetLots =
          (_loadedSalary?.lotTarget ?? 100).toStringAsFixed(0);
      final kind = _tourMode == _DashboardTourMode.exclusive
          ? DashboardTourKind.exclusive
          : DashboardTourKind.normal;
      final content = await _tourRepository.fetch(
        kind: kind,
        rankName: rankName,
        targetLots: targetLots,
      );
      if (!mounted) return;

      final targets = _tourTargets(content);
      if (targets.isEmpty) return;

      _tourOverlay?.remove();
      _tourOverlay = OverlayEntry(
        builder: (context) => ClientsTourOverlay(
          targets: targets,
          content: content,
          onClose: _closeTourOverlay,
        ),
      );
      Overlay.of(context).insert(_tourOverlay!);
    } on ClientsTourException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message, textAlign: TextAlign.right)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.loadTourError, textAlign: TextAlign.right),
        ),
      );
    } finally {
      if (mounted) setState(() => _tourLoading = false);
    }
  }

  static String _format(num value) => value.toStringAsFixed(2);

  static String _count(int value) => value.toString();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) => FutureBuilder<
        ({
          AgentSalary salary,
          TradingStatistics stats,
          AgencyRankCardData rankCard,
        })>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.teal),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                AppStrings.loadDashboardError,
                style: TextStyle(color: _mutedText, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final salary = snapshot.data!.salary;
        final stats = snapshot.data!.stats;
        final rankCard = snapshot.data!.rankCard;
        _loadedSalary = salary;
        _loadedRankCard = rankCard;

        return KeyedSubtree(
          key: _pageKey,
          child: Stack(
            children: [
              SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_canShowTour) ...[
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: KeyedSubtree(
                        key: GeneralTourAnchors.pageTourHelp,
                        child: _DashboardTourButton(
                          loading: _tourLoading,
                          onTap: _startTour,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  KeyedSubtree(
                    key: _agentRankCardKey,
                    child: _AgencyRankCard(
                      data: rankCard,
                      showExclusiveConversionCta: _showExclusiveConversionCta,
                      exclusiveConversionKey: _exclusiveConversionKey,
                      onExclusiveConversionTap: () =>
                          showChangeToExclusiveDialog(context),
                    ),
                  ),
                  if (_showSalaryPerformanceSection) ...[
                    const SizedBox(height: 10),
                    KeyedSubtree(
                      key: _salaryCardKey,
                      child: _grid(
                        [
                          _MiniStat(
                            AppStrings.dueSalary,
                            _format(salary.salary),
                            mutedValue: salary.salary == 0,
                          ),
                          _MiniStat(
                            AppStrings.baseSalary,
                            _format(salary.baseSalary),
                          ),
                          _MiniStat(
                            AppStrings.depositedAccountsLot,
                            _format(salary.lot),
                            mutedValue: salary.lot == 0,
                          ),
                          _MiniStat(
                            AppStrings.lot,
                            _format(salary.lotTarget),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: KeyedSubtree(
                              key: _lotBonusKey,
                              child: _DashboardCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.lotReward,
                                      style: TextStyle(
                                        color: _mutedText,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '\$${_format(salary.lotsReward)}',
                                      style: const TextStyle(
                                        color: AppColors.gold,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DashboardCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.totalPoints,
                                    style: TextStyle(
                                      color: _mutedText,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _format(salary.points),
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        _format(salary.pointsTarget),
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _ProgressBar(value: salary.pointsProgress),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  KeyedSubtree(
                    key: _customersAccountsKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DashboardCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _SectionHeader(
                                title: AppStrings.clients,
                                icon: Icons.groups_rounded,
                                total: _count(stats.totalClients),
                              ),
                              const SizedBox(height: 10),
                              _StatListRow(
                                icon: Icons.verified_user_rounded,
                                label: AppStrings.verifiedClients,
                                value: _count(stats.kycClients),
                                accent: AppColors.accentGreen,
                              ),
                              const SizedBox(height: 8),
                              _StatListRow(
                                icon: Icons.person_off_outlined,
                                label: AppStrings.unverifiedClients,
                                value: _count(stats.nonKycClients),
                                accent: AppColors.accentRed,
                              ),
                              const SizedBox(height: 8),
                              _StatListRow(
                                icon: Icons.show_chart_rounded,
                                label: AppStrings.tradingDepositors,
                                value: _count(stats.realFundedClients),
                                accent: AppColors.accentGreen,
                              ),
                              const SizedBox(height: 8),
                              _StatListRow(
                                icon: Icons.attach_money_rounded,
                                label: AppStrings.depositorsNoTrading,
                                value: _count(stats.fundedClients),
                                accent: AppColors.accentRed,
                              ),
                              const SizedBox(height: 8),
                              _StatListRow(
                                icon: Icons.trending_up_rounded,
                                label: AppStrings.depositorsWithBalance,
                                value: _count(stats.fundedWithBalanceClients),
                                accent: AppColors.accentGreen,
                              ),
                              const SizedBox(height: 8),
                              _StatListRow(
                                icon: Icons.trending_down_rounded,
                                label: AppStrings.depositorsWithoutBalance,
                                value: _count(stats.fundedWithoutBalanceClients),
                                accent: AppColors.accentRed,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        _DashboardCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _SectionHeader(
                                title: AppStrings.accounts,
                                icon: Icons.account_balance_wallet_outlined,
                                total: _count(stats.totalAccounts),
                              ),
                              const SizedBox(height: 10),
                              _StatListRow(
                                icon: Icons.show_chart_rounded,
                                label: AppStrings.activeAccounts,
                                value: _count(stats.activeAccounts),
                                accent: AppColors.accentGreen,
                              ),
                              const SizedBox(height: 8),
                              _StatListRow(
                                icon: Icons.cancel_outlined,
                                label: AppStrings.archivedAccounts,
                                value: _count(stats.inactiveAccounts),
                                accent: AppColors.accentRed,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  KeyedSubtree(
                    key: _chartsKey,
                    child: const TimelineStatsSection(),
                  ),
                ],
              ),
            ),
            ],
          ),
        );
      },
      ),
    );
  }

  Widget _grid(List<_MiniStat> items) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _MiniStatCard(stat: items[i])),
              const SizedBox(width: 10),
              Expanded(child: _MiniStatCard(stat: items[i + 1])),
            ],
          ),
        ],
      ],
    );
  }
}

class _AgencyRankCard extends StatelessWidget {
  const _AgencyRankCard({
    required this.data,
    this.showExclusiveConversionCta = false,
    this.exclusiveConversionKey,
    this.onExclusiveConversionTap,
  });

  final AgencyRankCardData data;
  final bool showExclusiveConversionCta;
  final GlobalKey? exclusiveConversionKey;
  final VoidCallback? onExclusiveConversionTap;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.white.withValues(alpha: 0.55);
    final formatter = AgentTierService.instance;

    return Container(
      decoration: appCardDecoration(
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.navyDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.6),
                        ),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_outlined,
                        color: AppColors.gold,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        data.agencyName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navyDark,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Text(
                        data.programBadge,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                if (showExclusiveConversionCta) ...[
                  const SizedBox(height: 12),
                  KeyedSubtree(
                    key: exclusiveConversionKey,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onExclusiveConversionTap,
                        borderRadius: BorderRadius.circular(999),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _gold.withValues(alpha: 0.55),
                            ),
                            color: _gold.withValues(alpha: 0.08),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                color: _gold,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  AppStrings.switchToExclusiveAgency,
                                  style: const TextStyle(
                                    color: _gold,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Divider(
                  color: AppColors.white.withValues(alpha: 0.1),
                  height: 1,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            AppStrings.currentRank,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              data.currentRankName,
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            AppStrings.nextRank,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              data.nextRankName ?? '—',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (data.progressTitle != null ||
              data.requirementsText != null ||
              data.progressItems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navyDark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                    if (data.progressTitle != null)
                      _RankProgressHeader(title: data.progressTitle!),
                    if (data.progressItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                      for (var i = 0; i < data.progressItems.length; i++) ...[
                        if (i > 0) const SizedBox(height: 14),
                        _RankProgress(
                          label: data.progressItems[i].label,
                          current: formatter.formatCount(
                            data.progressItems[i].current,
                          ),
                          total: formatter.formatCount(
                            data.progressItems[i].target,
                          ),
                          percent: data.progressItems[i].percentText,
                          progress: data.progressItems[i].progress,
                        ),
                      ],
                    ] else if (data.requirementsText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        data.requirementsText!,
                        style: TextStyle(
                          color: muted,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankProgressHeader extends StatefulWidget {
  const _RankProgressHeader({required this.title});

  final String title;

  @override
  State<_RankProgressHeader> createState() => _RankProgressHeaderState();
}

class _RankProgressHeaderState extends State<_RankProgressHeader> {
  bool _showInfo = false;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.white.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _showInfo = !_showInfo),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Icon(
                    Icons.info_outline_rounded,
                    color: _showInfo ? AppColors.teal : muted,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_showInfo) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1730),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Text(
              AppStrings.rankProgressConditionInfo,
              textAlign: LocaleController.instance.isArabic
                  ? TextAlign.right
                  : TextAlign.left,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.82),
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.total,
  });

  final String title;
  final IconData icon;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.white, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.navyDark,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            total,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat {
  const _MiniStat(this.title, this.value, {this.mutedValue = false});

  final String title;
  final String value;
  final bool mutedValue;
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({required this.stat});

  final _MiniStat stat;

  @override
  Widget build(BuildContext context) {
    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stat.title,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.55),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            stat.value,
            style: TextStyle(
              color: stat.mutedValue
                  ? AppColors.white.withValues(alpha: 0.55)
                  : AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: appCardDecoration(
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
        ),
      ),
      child: child,
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 6,
        backgroundColor: _barBg,
        color: AppColors.gold,
      ),
    );
  }
}

class _RankProgress extends StatelessWidget {
  const _RankProgress({
    required this.label,
    required this.current,
    required this.total,
    required this.percent,
    required this.progress,
  });

  final String label;
  final String current;
  final String total;
  final String percent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.55),
                    fontSize: 12,
                  ),
                  children: [
                    TextSpan(text: '$label '),
                    TextSpan(
                      text: '$current / $total',
                      style: const TextStyle(color: AppColors.white),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              percent,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ProgressBar(value: progress),
      ],
    );
  }
}

class _StatListRow extends StatelessWidget {
  const _StatListRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: appCardDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: accent.withValues(alpha: 0.6),
              ),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.white, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardTourButton extends StatelessWidget {
  const _DashboardTourButton({
    required this.loading,
    required this.onTap,
  });

  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: loading
                  ? AppColors.teal.withValues(alpha: 0.5)
                  : AppColors.white.withValues(alpha: 0.12),
            ),
          ),
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(9),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.teal,
                  ),
                )
              : const Icon(
                  Icons.help_outline_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
        ),
      ),
    );
  }
}
