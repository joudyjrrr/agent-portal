import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/data/statistics_repository.dart';
import '../../home/models/trading_statistics.dart';
import '../../home/widgets/app_pagination_bar.dart';
import '../data/clients_repository.dart';
import '../data/clients_tour_repository.dart';
import '../models/client_item.dart';
import '../models/clients_filters.dart';
import '../models/clients_tour_content.dart';
import 'client_card.dart';
import 'clients_filter_dialog.dart';
import 'clients_stats_dialog.dart';
import 'clients_tour_overlay.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

class ClientsBody extends StatefulWidget {
  const ClientsBody({super.key});

  @override
  State<ClientsBody> createState() => _ClientsBodyState();
}

class _ClientsBodyState extends State<ClientsBody> {
  final _clientsRepository = ClientsRepository();
  final _statisticsRepository = StatisticsRepository();
  final _tourRepository = ClientsTourRepository();
  final _pageKey = GlobalKey();
  final _toolbarKey = GlobalKey();
  final _statsButtonKey = GlobalKey();
  final _statsModalKey = GlobalKey();
  final _quickStatsKey = GlobalKey();
  final _clientCardKey = GlobalKey();
  final _paginationKey = GlobalKey();

  ClientsSortField _sortField = ClientsSortField.totalCommissions;
  String _orderDir = 'desc';
  ClientsFilters _filters = ClientsFilters.empty;
  bool _loading = true;
  bool _tourLoading = false;
  bool _showTour = false;
  bool _showTourStatsModal = false;
  String? _error;
  ClientsPage? _clientsPage;
  TradingStatistics? _stats;
  ClientsTourContent? _tourContent;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _clientsRepository.fetchClients(
          orderBy: _sortField,
          orderDir: _orderDir,
          filters: _filters,
        ),
        _statisticsRepository.fetchStatistics(),
      ]);

      if (!mounted) return;
      setState(() {
        _clientsPage = results[0] as ClientsPage;
        _stats = results[1] as TradingStatistics;
        _loading = false;
      });
    } on ClientsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadClientsError;
        _loading = false;
      });
    }
  }

  void _toggleOrderDir() {
    setState(() {
      _orderDir = _orderDir == 'desc' ? 'asc' : 'desc';
    });
    _load();
  }

  void _onSortChanged(ClientsSortField field) {
    if (field == _sortField) return;
    setState(() => _sortField = field);
    _load();
  }

  Future<void> _openStats() async {
    await showClientsStatsDialog(context);
  }

  Future<void> _openFilters() async {
    final result = await showClientsFilterDialog(
      context,
      initial: _filters,
    );
    if (result == null || !mounted) return;
    setState(() => _filters = result);
    await _load();
  }

  Future<void> _startTour() async {
    if (_tourLoading) return;
    setState(() => _tourLoading = true);

    try {
      final content = await _tourRepository.fetch();
      if (!mounted) return;
      setState(() {
        _tourContent = content;
        _showTour = true;
        _tourLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _tourLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.loadTourError),
          backgroundColor: AppColors.navy,
        ),
      );
    }
  }

  List<ClientsTourTarget> _tourTargets(bool hasClients) {
    return [
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      if (hasClients)
        ClientsTourTarget(id: 'clientCard', key: _clientCardKey, padding: 8),
      ClientsTourTarget(id: 'quickStats', key: _quickStatsKey, padding: 10),
      ClientsTourTarget(id: 'filtersControls', key: _toolbarKey, padding: 8),
      ClientsTourTarget(id: 'statisticsButton', key: _statsButtonKey, padding: 8),
      ClientsTourTarget(id: 'statsModal', key: _statsModalKey, padding: 8),
      ClientsTourTarget(id: 'pagination', key: _paginationKey, padding: 8),
    ];
  }

  void _onTourStepChanged(String stepId) {
    final shouldShowStatsModal = stepId == 'statsModal';
    if (_showTourStatsModal == shouldShowStatsModal) return;
    setState(() => _showTourStatsModal = shouldShowStatsModal);
  }

  void _closeTour() {
    setState(() {
      _showTour = false;
      _showTourStatsModal = false;
    });
  }

  String _sortLabel(ClientsSortField field) => switch (field) {
        ClientsSortField.numberOfAccounts => AppStrings.numberOfAccounts,
        ClientsSortField.totalBalance => AppStrings.totalBalance,
        ClientsSortField.totalCommissions => AppStrings.totalCommissions,
        ClientsSortField.registrationDate => AppStrings.registrationDate,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        if (_loading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.teal),
          );
        }

        if (_error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _error!,
                style: TextStyle(color: _mutedText, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final stats = _stats!;
        final clients = _clientsPage!.clients;

        return Stack(
          children: [
            KeyedSubtree(
              key: _pageKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KeyedSubtree(
                            key: _toolbarKey,
                            child: _Toolbar(
                              sortField: _sortField,
                              orderDir: _orderDir,
                              sortLabel: _sortLabel,
                              filtersActive: _filters.hasActive,
                              tourLoading: _tourLoading,
                              statsButtonKey: _statsButtonKey,
                              onSortChanged: _onSortChanged,
                              onToggleOrder: _toggleOrderDir,
                              onStatsTap: _openStats,
                              onFilterTap: _openFilters,
                              onTourTap: _startTour,
                            ),
                          ),
                          const SizedBox(height: 12),
                          KeyedSubtree(
                            key: _quickStatsKey,
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: _SummaryCard(
                                      title: AppStrings.clients,
                                      value: '${stats.totalClients}',
                                      subtitle: AppStrings.clientsSummary(
                                        stats.kycClients,
                                        stats.nonKycClients,
                                      ),
                                      gradientColors: const [
                                        Color(0xFFD8B4FE),
                                        Color(0xFF9333EA),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SummaryCard(
                                      title: AppStrings.numberOfAccounts,
                                      value: '${stats.totalAccounts}',
                                      subtitle: AppStrings.accountsSummary(
                                        stats.activeAccounts,
                                        stats.inactiveAccounts,
                                      ),
                                      gradientColors: const [
                                        Color(0xFF67E8F9),
                                        Color(0xFF2563EB),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _ClientGrid(
                            clients: clients,
                            firstCardKey: _clientCardKey,
                          ),
                        ],
                      ),
                    ),
                  ),
                  FixedPaginationFooter(
                    pagination: KeyedSubtree(
                      key: _paginationKey,
                      child: AppPaginationBar(
                        currentPage: _clientsPage!.currentPage == 0
                            ? 1
                            : _clientsPage!.currentPage,
                        lastPage: _clientsPage!.lastPage == 0
                            ? 1
                            : _clientsPage!.lastPage,
                        perPage: 24,
                        onPrevious: () {},
                        onNext: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showTour && _tourContent != null)
              if (_showTourStatsModal)
                Positioned.fill(
                  child: Center(
                    child: Container(
                      key: _statsModalKey,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: const ClientsStatsDialog(),
                    ),
                  ),
                ),
            if (_showTour && _tourContent != null)
              ClientsTourOverlay(
                targets: _tourTargets(clients.isNotEmpty),
                content: _tourContent!,
                onStepChanged: _onTourStepChanged,
                onClose: _closeTour,
              ),
          ],
        );
      },
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.sortField,
    required this.orderDir,
    required this.sortLabel,
    required this.filtersActive,
    required this.onSortChanged,
    required this.onToggleOrder,
    required this.onStatsTap,
    required this.onFilterTap,
    required this.onTourTap,
    required this.statsButtonKey,
    required this.tourLoading,
  });

  final ClientsSortField sortField;
  final String orderDir;
  final String Function(ClientsSortField) sortLabel;
  final bool filtersActive;
  final ValueChanged<ClientsSortField> onSortChanged;
  final VoidCallback onToggleOrder;
  final VoidCallback onStatsTap;
  final VoidCallback onFilterTap;
  final VoidCallback onTourTap;
  final GlobalKey statsButtonKey;
  final bool tourLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconBtn(
          icon: Icons.help_outline_rounded,
          onTap: onTourTap,
          active: tourLoading,
        ),
        const SizedBox(width: 6),
        KeyedSubtree(
          key: statsButtonKey,
          child: _IconBtn(
            icon: Icons.pie_chart_outline_rounded,
            onTap: onStatsTap,
          ),
        ),
        const SizedBox(width: 6),
        _IconBtn(
          icon: Icons.tune_rounded,
          onTap: onFilterTap,
          active: filtersActive,
        ),
        const Spacer(),
        _IconBtn(
          icon: orderDir == 'desc'
              ? Icons.arrow_downward_rounded
              : Icons.arrow_upward_rounded,
          onTap: onToggleOrder,
        ),
        const SizedBox(width: 8),
        _SortPicker(
          sortField: sortField,
          sortLabel: sortLabel,
          onChanged: onSortChanged,
        ),
      ],
    );
  }
}

class _SortPicker extends StatelessWidget {
  const _SortPicker({
    required this.sortField,
    required this.sortLabel,
    required this.onChanged,
  });

  final ClientsSortField sortField;
  final String Function(ClientsSortField) sortLabel;
  final ValueChanged<ClientsSortField> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ClientsSortField>(
      initialValue: sortField,
      onSelected: onChanged,
      color: AppColors.navy,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      constraints: const BoxConstraints(minWidth: 240),
      offset: const Offset(0, 42),
      itemBuilder: (context) => [
        for (final field in ClientsSortField.values)
          PopupMenuItem<ClientsSortField>(
            value: field,
            padding: EdgeInsets.zero,
            child: _SortMenuItem(
              label: sortLabel(field),
              selected: field == sortField,
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.white.withValues(alpha: 0.7),
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              sortLabel(sortField),
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.visible,
              softWrap: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _SortMenuItem extends StatelessWidget {
  const _SortMenuItem({
    required this.label,
    required this.selected,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: selected
          ? AppColors.white.withValues(alpha: 0.08)
          : Colors.transparent,
      child: Row(
        children: [
          if (selected)
            const Icon(Icons.check, color: AppColors.white, size: 18)
          else
            const SizedBox(width: 18),
          const SizedBox(width: 10),
          Flexible(
            fit: FlexFit.loose,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.visible,
              softWrap: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final iconColor = active ? AppColors.accentGreen : AppColors.white;
    final borderColor = active
        ? AppColors.accentGreen.withValues(alpha: 0.45)
        : AppColors.white.withValues(alpha: 0.1);
    final bgColor = active
        ? AppColors.accentGreen.withValues(alpha: 0.12)
        : AppColors.navy;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
      ),
    );
  }
}

class _ClientGrid extends StatelessWidget {
  const _ClientGrid({required this.clients, required this.firstCardKey});

  final List<ClientItem> clients;
  final GlobalKey firstCardKey;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    for (var i = 0; i < clients.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 10));

      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClientCard(
                key: i == 0 ? firstCardKey : null,
                client: clients[i],
              ),
            ),
            if (i + 1 < clients.length) ...[
              const SizedBox(width: 10),
              Expanded(child: ClientCard(client: clients[i + 1])),
            ] else
              const Expanded(child: SizedBox()),
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.gradientColors,
  });

  final String title;
  final String value;
  final String subtitle;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gradientColors,
                ).createShader(bounds),
                child: Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              subtitle,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.55),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
