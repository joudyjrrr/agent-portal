import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../home/widgets/app_pagination_bar.dart';
import '../../home/widgets/date_range_picker_dialog.dart';
import '../data/commissions_repository.dart';
import '../data/commissions_tour_repository.dart';
import '../models/commission_item.dart';
import '../models/commissions_filters.dart';
import 'commission_card.dart';
import 'commissions_stats_dialog.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

class CommissionsBody extends StatefulWidget {
  const CommissionsBody({super.key});

  @override
  State<CommissionsBody> createState() => _CommissionsBodyState();
}

class _CommissionsBodyState extends State<CommissionsBody> {
  final _repository = CommissionsRepository();
  final _tourRepository = CommissionsTourRepository();
  final _searchController = TextEditingController();
  final _pageKey = GlobalKey();
  final _toolbarKey = GlobalKey();
  final _filtersKey = GlobalKey();
  final _statsButtonKey = GlobalKey();
  final _totalStatsKey = GlobalKey();
  final _commissionCardKey = GlobalKey();
  final _paginationKey = GlobalKey();
  final _statsModalKey = GlobalKey();

  CommissionsFilters _filters = CommissionsFilters.empty;
  bool _loading = true;
  bool _searchHasText = false;
  bool _tourLoading = false;
  bool _showTour = false;
  bool _showTourStatsModal = false;
  int _tourStatsTab = 0;
  String? _error;
  CommissionsPage? _page;
  int _currentPage = 1;
  ClientsTourContent? _tourContent;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchTextChanged);
    _load(page: 1);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchTextChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    final hasText = _searchController.text.isNotEmpty;
    if (hasText != _searchHasText) {
      setState(() => _searchHasText = hasText);
    }
  }

  Future<void> _load({required int page}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _repository.fetchCommissions(
        page: page,
        filters: _filters,
      );

      if (!mounted) return;
      setState(() {
        _page = result;
        _currentPage = result.currentPage == 0 ? page : result.currentPage;
        _loading = false;
      });
    } on CommissionsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadCommissionsError;
        _loading = false;
      });
    }
  }

  void _submitSearch([String? value]) {
    final query = (value ?? _searchController.text).trim();
    setState(() {
      _filters = _filters.copyWith(accountNumber: query);
    });
    _load(page: 1);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _filters = _filters.copyWith(clearAccountNumber: true);
    });
    _load(page: 1);
  }

  Future<void> _openStats() async {
    await showCommissionsStatsDialog(context);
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

  List<ClientsTourTarget> _tourTargets(bool hasCommissions) {
    return [
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      if (hasCommissions)
        ClientsTourTarget(
          id: 'commissionCard',
          key: _commissionCardKey,
          padding: 8,
        ),
      ClientsTourTarget(id: 'totalStats', key: _totalStatsKey, padding: 8),
      ClientsTourTarget(id: 'filtersControls', key: _filtersKey, padding: 8),
      ClientsTourTarget(
        id: 'statisticsButton',
        key: _statsButtonKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'statisticsLots',
        key: _statsModalKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'statisticsTop',
        key: _statsModalKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'paginationNavigation',
        key: _paginationKey,
        padding: 8,
      ),
    ];
  }

  void _onTourStepChanged(String stepId) {
    final shouldShowStatsModal =
        stepId == 'statisticsLots' || stepId == 'statisticsTop';
    final tabIndex = stepId == 'statisticsTop' ? 1 : 0;
    if (_showTourStatsModal == shouldShowStatsModal &&
        _tourStatsTab == tabIndex) {
      return;
    }
    setState(() {
      _showTourStatsModal = shouldShowStatsModal;
      _tourStatsTab = tabIndex;
    });
  }

  void _closeTour() {
    setState(() {
      _showTour = false;
      _showTourStatsModal = false;
    });
  }

  Future<void> _openDateFilter() async {
    final now = DateTime.now();
    final range = await showAppDateRangePicker(
      context,
      initialFrom: _filters.from ?? now,
      initialTo: _filters.to ?? now,
    );
    if (range == null || !mounted) return;

    setState(() {
      _filters = _filters.copyWith(from: range.start, to: range.end);
    });
    await _load(page: 1);
  }

  void _clearDateFilter() {
    setState(() {
      _filters = _filters.copyWith(clearFrom: true, clearTo: true);
    });
    _load(page: 1);
  }

  void _goToPage(int page) {
    if (_page == null) return;
    final lastPage = _page!.lastPage == 0 ? 1 : _page!.lastPage;
    if (page < 1 || page > lastPage || page == _currentPage) return;
    _load(page: page);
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
                            KeyedSubtree(
                              key: _toolbarKey,
                              child: _Toolbar(
                                searchController: _searchController,
                                totalProfit: page.totalProfit,
                                dateFilterActive: _filters.hasDateFilter,
                                showClearSearch: _searchHasText,
                                tourLoading: _tourLoading,
                                filtersKey: _filtersKey,
                                statsButtonKey: _statsButtonKey,
                                totalStatsKey: _totalStatsKey,
                                dateFilter: _filters.hasDateFilter
                                    ? _DateFilterChip(
                                        from: _filters.from!,
                                        to: _filters.to!,
                                        onClear: _clearDateFilter,
                                      )
                                    : null,
                                onSearchSubmitted: _submitSearch,
                                onClearSearch: _clearSearch,
                                onDateFilterTap: _openDateFilter,
                                onStatsTap: _openStats,
                                onTourTap: _startTour,
                              ),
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
                                  AppStrings.noCommissions,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: _mutedText, fontSize: 14.sp),
                                ),
                              )
                            else
                              _CommissionGrid(
                                items: items,
                                firstCardKey: _commissionCardKey,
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
            if (_showTour && _tourContent != null && _showTourStatsModal)
              Positioned.fill(
                child: Center(
                  child: Container(
                    key: _statsModalKey,
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    child: CommissionsStatsDialog(
                      embedded: true,
                      initialTabIndex: _tourStatsTab,
                      onClose: _closeTour,
                    ),
                  ),
                ),
              ),
            if (_showTour && _tourContent != null)
              ClientsTourOverlay(
                targets: _tourTargets(items.isNotEmpty),
                content: _tourContent!,
                modalStepIds: const {'statisticsLots', 'statisticsTop'},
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
    required this.searchController,
    required this.totalProfit,
    required this.dateFilterActive,
    required this.showClearSearch,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onDateFilterTap,
    required this.onStatsTap,
    required this.onTourTap,
    required this.filtersKey,
    required this.statsButtonKey,
    required this.totalStatsKey,
    required this.tourLoading,
    this.dateFilter,
  });

  final TextEditingController searchController;
  final String totalProfit;
  final bool dateFilterActive;
  final bool showClearSearch;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final VoidCallback onDateFilterTap;
  final VoidCallback onStatsTap;
  final VoidCallback onTourTap;
  final GlobalKey filtersKey;
  final GlobalKey statsButtonKey;
  final GlobalKey totalStatsKey;
  final bool tourLoading;
  final Widget? dateFilter;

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
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _IconBtn(
                  icon: Icons.help_outline_rounded,
                  onTap: onTourTap,
                  active: tourLoading,
                ),
                SizedBox(width: 6.w),
                KeyedSubtree(
                  key: statsButtonKey,
                  child: _IconBtn(
                    icon: Icons.pie_chart_outline_rounded,
                    onTap: onStatsTap,
                  ),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: KeyedSubtree(
                    key: filtersKey,
                    child: Row(
                      children: [
                        _IconBtn(
                          icon: Icons.calendar_month_outlined,
                          onTap: onDateFilterTap,
                          active: dateFilterActive,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.search,
                            onSubmitted: onSearchSubmitted,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 11.sp,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: AppStrings.searchByAccountNumber,
                              hintStyle: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.35),
                                fontSize: 11.sp,
                              ),
                              filled: true,
                              fillColor: AppColors.white.withValues(alpha: 0.1),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 8.h,
                              ),
                              suffixIcon: showClearSearch
                                  ? IconButton(
                                      onPressed: onClearSearch,
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: AppColors.accentRed
                                            .withValues(alpha: 0.9),
                                        size: 16.sp,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: BoxConstraints(
                                        minWidth: 28.w,
                                        minHeight: 28.w,
                                      ),
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color: AppColors.teal.withValues(alpha: 0.45),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color: AppColors.teal.withValues(alpha: 0.45),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  color: AppColors.teal.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 18.w),
                KeyedSubtree(
                  key: totalStatsKey,
                  child: _TotalProfitSummary(totalProfit: totalProfit),
                ),
              ],
            ),
          ),
          if (dateFilter != null) ...[
            SizedBox(height: 10.h),
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.white.withValues(alpha: 0.08),
            ),
            SizedBox(height: 10.h),
            dateFilter!,
          ],
        ],
      ),
    );
  }
}

class _DateFilterChip extends StatelessWidget {
  const _DateFilterChip({
    required this.from,
    required this.to,
    required this.onClear,
  });

  final DateTime from;
  final DateTime to;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final label =
        '${CommissionsFilters.displayChipDate(from)} ${AppStrings.dateRangeTo} ${CommissionsFilters.displayChipDate(to)}';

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

class _TotalProfitSummary extends StatelessWidget {
  const _TotalProfitSummary({required this.totalProfit});

  final String totalProfit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.totalCommissions,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.65),
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              totalProfit,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            SizedBox(width: 5.w),
            Container(
              width: 7.w,
              height: 7.w,
              decoration: const BoxDecoration(
                color: Color(0xFF15803D),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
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
    final iconColor = active ? const Color(0xFF15803D) : AppColors.white;
    final borderColor = active
        ? const Color(0xFF15803D).withValues(alpha: 0.45)
        : AppColors.white.withValues(alpha: 0.1);
    final bgColor = active
        ? const Color(0xFF15803D).withValues(alpha: 0.12)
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

class _CommissionGrid extends StatelessWidget {
  const _CommissionGrid({
    required this.items,
    required this.firstCardKey,
  });

  final List<CommissionItem> items;
  final GlobalKey firstCardKey;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: 10.h));

      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CommissionCard(
                key: i == 0 ? firstCardKey : null,
                commission: items[i],
              ),
            ),
            if (i + 1 < items.length) ...[
              SizedBox(width: 10.w),
              Expanded(child: CommissionCard(commission: items[i + 1])),
            ] else
              Expanded(child: SizedBox(height: 0, width: 0)),
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}
