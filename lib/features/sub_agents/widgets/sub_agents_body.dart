import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../home/widgets/app_pagination_bar.dart';
import '../data/sub_agents_repository.dart';
import '../data/sub_agents_tour_repository.dart';
import '../models/sub_agent_item.dart';
import '../models/sub_agents_filters.dart';
import 'sub_agent_card.dart';
import 'sub_agents_filter_dialog.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

class SubAgentsBody extends StatefulWidget {
  const SubAgentsBody({super.key});

  @override
  State<SubAgentsBody> createState() => _SubAgentsBodyState();
}

class _SubAgentsBodyState extends State<SubAgentsBody> {
  final _repository = SubAgentsRepository();
  final _tourRepository = SubAgentsTourRepository();

  final _pageKey = GlobalKey();
  final _quickStatsKey = GlobalKey();
  final _filtersKey = GlobalKey();
  final _subIBCardKey = GlobalKey();
  final _paginationKey = GlobalKey();

  bool _loading = true;
  String? _error;
  SubAgentsPage? _page;
  int _currentPage = 1;
  SubAgentsFilters _filters = SubAgentsFilters.empty;
  bool _tourLoading = false;
  bool _showTour = false;
  ClientsTourContent? _tourContent;

  @override
  void initState() {
    super.initState();
    _load(page: 1);
  }

  Future<void> _load({required int page}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _repository.fetchSubAgents(
        page: page,
        filters: _filters,
      );
      if (!mounted) return;
      setState(() {
        _page = result;
        _currentPage = result.currentPage == 0 ? page : result.currentPage;
        _loading = false;
      });
    } on SubAgentsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadSubAgentsError;
        _loading = false;
      });
    }
  }

  void _goToPage(int page) {
    if (_page == null) return;
    final lastPage = _page!.lastPage == 0 ? 1 : _page!.lastPage;
    if (page < 1 || page > lastPage || page == _currentPage) return;
    _load(page: page);
  }

  Future<void> _openFilters() async {
    final result = await showSubAgentsFilterDialog(
      context,
      initial: _filters,
    );
    if (result == null || !mounted) return;
    setState(() => _filters = result);
    await _load(page: 1);
  }

  void _clearFilters() {
    setState(() => _filters = SubAgentsFilters.empty);
    _load(page: 1);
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

  List<ClientsTourTarget> _tourTargets(bool hasItems) {
    return [
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      if (hasItems)
        ClientsTourTarget(id: 'subIBCard', key: _subIBCardKey, padding: 8),
      ClientsTourTarget(id: 'filters', key: _filtersKey, padding: 8),
      ClientsTourTarget(id: 'quickStats', key: _quickStatsKey, padding: 10),
      ClientsTourTarget(
        id: 'paginationNavigation',
        key: _paginationKey,
        padding: 8,
      ),
    ];
  }

  void _closeTour() {
    setState(() => _showTour = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        if (_loading && _page == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.teal),
          );
        }

        if (_error != null && _page == null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _error!,
                    style: TextStyle(color: _mutedText, fontSize: 14.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  TextButton(
                    onPressed: () => _load(page: _currentPage),
                    child: Text(AppStrings.retry),
                  ),
                ],
              ),
            ),
          );
        }

        final page = _page!;
        final items = page.items;
        final lastPage = page.lastPage == 0 ? 1 : page.lastPage;
        final totalCount = page.total == 0 ? items.length : page.total;

        return Stack(
          children: [
            KeyedSubtree(
              key: _pageKey,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.teal,
                      backgroundColor: AppColors.navy,
                      onRefresh: () => _load(page: _currentPage),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 8.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Toolbar(
                              totalCount: totalCount,
                              filters: _filters,
                              quickStatsKey: _quickStatsKey,
                              filtersKey: _filtersKey,
                              tourLoading: _tourLoading,
                              onFilterTap: _openFilters,
                              onClearFilters: _clearFilters,
                              onTourTap: _startTour,
                            ),
                            SizedBox(height: 12.h),
                            if (_loading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.h),
                                child: const Center(
                                  child: CircularProgressIndicator(color: AppColors.teal),
                                ),
                              )
                            else if (items.isEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 48.h),
                                child: Text(
                                  AppStrings.noSubAgents,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: _mutedText, fontSize: 14.sp),
                                ),
                              )
                            else
                              _SubAgentGrid(
                                agents: items,
                                firstCardKey: _subIBCardKey,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  FixedPaginationFooter(
                    pagination: KeyedSubtree(
                      key: _paginationKey,
                      child: AppPaginationBar(
                        currentPage: _currentPage,
                        lastPage: lastPage,
                        perPage: page.perPage == 0 ? 20 : page.perPage,
                        onPrevious: () => _goToPage(_currentPage - 1),
                        onNext: () => _goToPage(_currentPage + 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showTour && _tourContent != null)
              ClientsTourOverlay(
                targets: _tourTargets(items.isNotEmpty),
                content: _tourContent!,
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
    required this.totalCount,
    required this.filters,
    required this.quickStatsKey,
    required this.filtersKey,
    required this.tourLoading,
    required this.onFilterTap,
    required this.onClearFilters,
    required this.onTourTap,
  });

  final int totalCount;
  final SubAgentsFilters filters;
  final GlobalKey quickStatsKey;
  final GlobalKey filtersKey;
  final bool tourLoading;
  final VoidCallback onFilterTap;
  final VoidCallback onClearFilters;
  final VoidCallback onTourTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              KeyedSubtree(
                key: quickStatsKey,
                child: _SummaryChip(totalCount: totalCount),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KeyedSubtree(
                    key: filtersKey,
                    child: _IconBtn(
                      icon: Icons.tune_rounded,
                      onTap: onFilterTap,
                      active: filters.hasActive,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  _IconBtn(
                    icon: Icons.help_outline_rounded,
                    onTap: onTourTap,
                    active: tourLoading,
                  ),
                ],
              ),
            ],
          ),
          if (filters.hasActive) ...[
            SizedBox(height: 10.h),
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.white.withValues(alpha: 0.08),
            ),
            SizedBox(height: 10.h),
            _FilterChip(
              label: filters.chipLabel,
              onClear: onClearFilters,
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.totalCount});

  final int totalCount;

  static const Color _blueValue = Color(0xFF60A5FA);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.subAgents,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.55),
                  fontSize: 10.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            '$totalCount',
            style: TextStyle(
              color: _blueValue,
              fontSize: 28.sp,
              fontWeight: FontWeight.w700,
              height: 1,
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
    final activeColor = const Color(0xFF38BDF8);
    final iconColor = active ? activeColor : AppColors.white;
    final borderColor = active
        ? activeColor.withValues(alpha: 0.45)
        : AppColors.white.withValues(alpha: 0.1);
    final bgColor = active
        ? activeColor.withValues(alpha: 0.12)
        : AppColors.white.withValues(alpha: 0.1);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, color: iconColor, size: 16.sp),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onClear});

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.85),
                fontSize: 11.sp,
              ),
            ),
          ),
          Material(
            color: AppColors.accentRed.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6.r),
            child: InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(6.r),
              child: Container(
                width: 24.w,
                height: 24.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: AppColors.accentRed.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.accentRed,
                  size: 14.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubAgentGrid extends StatelessWidget {
  const _SubAgentGrid({
    required this.agents,
    required this.firstCardKey,
  });

  final List<SubAgentItem> agents;
  final GlobalKey firstCardKey;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    for (var i = 0; i < agents.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: 10.h));

      final firstCard = SubAgentCard(agent: agents[i]);
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: i == 0
                  ? KeyedSubtree(key: firstCardKey, child: firstCard)
                  : firstCard,
            ),
            if (i + 1 < agents.length) ...[
              SizedBox(width: 10.w),
              Expanded(child: SubAgentCard(agent: agents[i + 1])),
            ] else
              Expanded(child: SizedBox(height: 0, width: 0)),
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}
