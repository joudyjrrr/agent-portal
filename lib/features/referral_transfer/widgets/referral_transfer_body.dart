import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../home/widgets/app_pagination_bar.dart';
import '../../home/widgets/date_range_picker_dialog.dart';
import '../data/referral_transfer_tour_repository.dart';
import '../data/timeline_repository.dart';
import '../models/timeline_filters.dart';
import '../models/timeline_item.dart';
import 'timeline_card.dart';
import 'timeline_filter_dialog.dart';
import 'referral_transfer_stats_dialog.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

class ReferralTransferBody extends StatefulWidget {
  const ReferralTransferBody({super.key});

  @override
  State<ReferralTransferBody> createState() => _ReferralTransferBodyState();
}

class _ReferralTransferBodyState extends State<ReferralTransferBody> {
  final _repository = TimelineRepository();
  final _tourRepository = ReferralTransferTourRepository();
  final _searchController = TextEditingController();
  final _pageKey = GlobalKey();
  final _toolbarKey = GlobalKey();
  final _filtersKey = GlobalKey();
  final _statsButtonKey = GlobalKey();
  final _quickStatsKey = GlobalKey();
  final _timelineCardKey = GlobalKey();
  final _paginationKey = GlobalKey();
  final _statsModalKey = GlobalKey();

  TimelineFilters _filters = TimelineFilters.empty;
  String _orderDir = 'desc';
  bool _loading = true;
  bool _searchHasText = false;
  bool _tourLoading = false;
  bool _showTour = false;
  bool _showTourStatsModal = false;
  bool _tourStatsDetailed = false;
  String? _error;
  TimelinePage? _page;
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
      final result = await _repository.fetchTimeline(
        page: page,
        filters: _filters.copyWith(orderDir: _orderDir),
      );

      if (!mounted) return;
      setState(() {
        _page = result;
        _currentPage = result.currentPage == 0 ? page : result.currentPage;
        _loading = false;
      });
    } on TimelineException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadTimelineError;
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

  void _toggleOrderDir() {
    setState(() {
      _orderDir = _orderDir == 'desc' ? 'asc' : 'desc';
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

  Future<void> _openStats() async {
    await showReferralTransferStatsDialog(context);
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
        ClientsTourTarget(
          id: 'timelineCard',
          key: _timelineCardKey,
          padding: 8,
        ),
      ClientsTourTarget(id: 'quickStats', key: _quickStatsKey, padding: 10),
      ClientsTourTarget(id: 'timelineToolbar', key: _toolbarKey, padding: 8),
      ClientsTourTarget(
        id: 'agencyStatsButton',
        key: _statsButtonKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'agencyStatsModern',
        key: _statsModalKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'agencyStatsLegacy',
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
        stepId == 'agencyStatsModern' || stepId == 'agencyStatsLegacy';
    final detailed = stepId == 'agencyStatsLegacy';
    if (_showTourStatsModal == shouldShowStatsModal &&
        _tourStatsDetailed == detailed) {
      return;
    }
    setState(() {
      _showTourStatsModal = shouldShowStatsModal;
      _tourStatsDetailed = detailed;
    });
  }

  void _closeTour() {
    setState(() {
      _showTour = false;
      _showTourStatsModal = false;
    });
  }

  Future<void> _openFilters() async {
    final result = await showTimelineFilterDialog(
      context,
      initial: _filters.copyWith(orderDir: _orderDir),
    );
    if (result == null || !mounted) return;
    setState(() => _filters = result.copyWith(orderDir: _orderDir));
    await _load(page: 1);
  }

  void _clearModalFilters() {
    setState(() {
      _filters = _filters.copyWith(clearModalFilters: true);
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
                                dateFilterActive: _filters.hasDateFilter,
                                modalFiltersActive: _filters.hasModalFilters,
                                showClearSearch: _searchHasText,
                                tourLoading: _tourLoading,
                                filtersKey: _filtersKey,
                                statsButtonKey: _statsButtonKey,
                                dateFilter: _filters.hasDateFilter
                                    ? _DateFilterChip(
                                        from: _filters.from!,
                                        to: _filters.to!,
                                        onClear: _clearDateFilter,
                                      )
                                    : null,
                                modalFilter: _filters.hasModalFilters
                                    ? _ModalFilterChip(
                                        label: _filters.filterChipLabel,
                                        onClear: _clearModalFilters,
                                      )
                                    : null,
                                onSearchSubmitted: _submitSearch,
                                onClearSearch: _clearSearch,
                                onDateFilterTap: _openDateFilter,
                                onFilterTap: _openFilters,
                                onStatsTap: _openStats,
                                onTourTap: _startTour,
                                orderDir: _orderDir,
                                onToggleOrderDir: _toggleOrderDir,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            KeyedSubtree(
                              key: _quickStatsKey,
                              child: _StatsRow(stats: page.stats),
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
                                  AppStrings.noTimelineEntries,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: _mutedText, fontSize: 14.sp),
                                ),
                              )
                            else
                              _TimelineGrid(
                                items: items,
                                firstCardKey: _timelineCardKey,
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
                        perPage: page.perPage == 0 ? 24 : page.perPage,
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
                    child: ReferralTransferStatsDialog(
                      embedded: true,
                      initialDetailed: _tourStatsDetailed,
                      onClose: _closeTour,
                    ),
                  ),
                ),
              ),
            if (_showTour && _tourContent != null)
              ClientsTourOverlay(
                targets: _tourTargets(items.isNotEmpty),
                content: _tourContent!,
                modalStepIds: const {'agencyStatsModern', 'agencyStatsLegacy'},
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
    required this.dateFilterActive,
    required this.modalFiltersActive,
    required this.showClearSearch,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onDateFilterTap,
    required this.onFilterTap,
    required this.onStatsTap,
    required this.onTourTap,
    required this.orderDir,
    required this.onToggleOrderDir,
    required this.filtersKey,
    required this.statsButtonKey,
    required this.tourLoading,
    this.dateFilter,
    this.modalFilter,
  });

  final TextEditingController searchController;
  final bool dateFilterActive;
  final bool modalFiltersActive;
  final bool showClearSearch;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final VoidCallback onDateFilterTap;
  final VoidCallback onFilterTap;
  final VoidCallback onStatsTap;
  final VoidCallback onTourTap;
  final String orderDir;
  final VoidCallback onToggleOrderDir;
  final GlobalKey filtersKey;
  final GlobalKey statsButtonKey;
  final bool tourLoading;
  final Widget? dateFilter;
  final Widget? modalFilter;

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
                  key: filtersKey,
                  child: _IconBtn(
                    icon: Icons.tune_rounded,
                    onTap: onFilterTap,
                    active: modalFiltersActive,
                  ),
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
                    style: TextStyle(color: AppColors.white, fontSize: 11.sp),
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
                                color: AppColors.accentRed.withValues(alpha: 0.9),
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
                SizedBox(width: 8.w),
                _SortOrderButton(
                  orderDir: orderDir,
                  onTap: onToggleOrderDir,
                ),
              ],
            ),
          ),
          if (dateFilter != null || modalFilter != null) ...[
            SizedBox(height: 10.h),
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.white.withValues(alpha: 0.08),
            ),
            SizedBox(height: 10.h),
            if (dateFilter != null) dateFilter!,
            if (dateFilter != null && modalFilter != null) SizedBox(height: 8.h),
            if (modalFilter != null) modalFilter!,
          ],
        ],
      ),
    );
  }
}

class _ModalFilterChip extends StatelessWidget {
  const _ModalFilterChip({
    required this.label,
    required this.onClear,
  });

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
        '${TimelineFilters.displayChipDate(from)} ${AppStrings.dateRangeTo} ${TimelineFilters.displayChipDate(to)}';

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

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final TimelineSummaryStats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PeriodStatsCard(
            title: AppStrings.today,
            dotColor: const Color(0xFF60A5FA),
            stats: stats.today,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _PeriodStatsCard(
            title: AppStrings.thisWeek,
            dotColor: const Color(0xFFF97316),
            stats: stats.week,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _PeriodStatsCard(
            title: AppStrings.thisMonth,
            dotColor: const Color(0xFFE879A9),
            stats: stats.month,
          ),
        ),
      ],
    );
  }
}

class _PeriodStatsCard extends StatelessWidget {
  const _PeriodStatsCard({
    required this.title,
    required this.dotColor,
    required this.stats,
  });

  final String title;
  final Color dotColor;
  final TimelinePeriodStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 7.w,
                height: 7.w,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _StatLine(
                  label: AppStrings.timelineIn,
                  value: stats.inCount,
                  color: const Color(0xFF4ADE80),
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _StatLine(
                  label: AppStrings.timelineOut,
                  value: stats.outCount,
                  color: const Color(0xFFFCA5A5),
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 10.sp),
        SizedBox(width: 3.w),
        Flexible(
          child: Text(
            '$label : $value',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.72),
              fontSize: 9.sp,
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineGrid extends StatelessWidget {
  const _TimelineGrid({
    required this.items,
    required this.firstCardKey,
  });

  final List<TimelineItem> items;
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
              child: i == 0
                  ? KeyedSubtree(
                      key: firstCardKey,
                      child: TimelineCard(item: items[i]),
                    )
                  : TimelineCard(item: items[i]),
            ),
            if (i + 1 < items.length) ...[
              SizedBox(width: 10.w),
              Expanded(child: TimelineCard(item: items[i + 1])),
            ] else
              Expanded(child: SizedBox(height: 0, width: 0)),
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}

class _SortOrderButton extends StatelessWidget {
  const _SortOrderButton({
    required this.orderDir,
    required this.onTap,
  });

  final String orderDir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAsc = orderDir == 'asc';

    return Material(
      color: AppColors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1),
              borderRadius: BorderRadius.circular(6.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              isAsc ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: AppColors.white,
              size: 14.sp,
            ),
          ),
        ),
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
