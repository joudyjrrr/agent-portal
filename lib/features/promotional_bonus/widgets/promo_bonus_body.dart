import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_labels.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../home/widgets/app_pagination_bar.dart';
import '../../home/widgets/date_range_picker_dialog.dart';
import '../data/promo_bonus_repository.dart';
import '../data/promo_bonus_tour_repository.dart';
import '../models/promo_bonus_cycle.dart';
import 'promo_bonus_cycle_batches_page.dart';
import 'promo_bonus_cycle_card.dart';

enum PromoBonusStatusFilter {
  all(null),
  active(1),
  complete(2),
  pending(3);

  const PromoBonusStatusFilter(this.apiValue);

  final int? apiValue;
}

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

const double _kHeaderRadius = 16;
const double _kHeaderIconBox = 30;
const double _kHeaderIconSize = 15;

class PromotionalBonusBody extends StatefulWidget {
  const PromotionalBonusBody({super.key});

  @override
  State<PromotionalBonusBody> createState() => _PromotionalBonusBodyState();
}

class _PromotionalBonusBodyState extends State<PromotionalBonusBody> {
  final _repository = PromoBonusRepository();
  final _tourRepository = PromoBonusTourRepository();
  final _pageKey = GlobalKey();
  final _toolbarKey = GlobalKey();
  final _cycleCardKey = GlobalKey();

  bool _loading = true;
  bool _tourLoading = false;
  bool _showTour = false;
  String? _error;
  PromoBonusCyclesPage? _page;
  ClientsTourContent? _tourContent;
  int _currentPage = 1;
  int _perPage = 24;
  PromoBonusStatusFilter _statusFilter = PromoBonusStatusFilter.all;
  DateTime? _dateFrom;
  DateTime? _dateTo;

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
      final result = await _repository.fetchCycles(
        page: page,
        perPage: _perPage,
        status: _statusFilter.apiValue,
      );
      if (!mounted) return;
      setState(() {
        _page = result;
        _currentPage = result.currentPage == 0 ? page : result.currentPage;
        _loading = false;
      });
    } on PromoBonusException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadPromoBonusError;
        _loading = false;
      });
    }
  }

  void _goToPage(int page) {
    if (_page == null) return;
    final lastPage = resolvePaginationLastPage(
      lastPage: _page!.lastPage,
      total: _page!.total,
      perPage: _perPage,
    );
    if (page < 1 || page > lastPage || page == _currentPage) return;
    _load(page: page);
  }

  void _changePerPage(int perPage) {
    if (perPage == _perPage) return;
    setState(() => _perPage = perPage);
    _load(page: 1);
  }

  void _onStatusChanged(PromoBonusStatusFilter filter) {
    if (_statusFilter == filter) return;
    setState(() => _statusFilter = filter);
    _load(page: 1);
  }

  Future<void> _openDateFilter() async {
    final now = DateTime.now();
    final range = await showAppDateRangePicker(
      context,
      initialFrom: _dateFrom ?? now,
      initialTo: _dateTo ?? now,
    );
    if (range == null || !mounted) return;
    setState(() {
      _dateFrom = range.start;
      _dateTo = range.end;
    });
  }

  void _clearDateFilter() {
    setState(() {
      _dateFrom = null;
      _dateTo = null;
    });
  }

  Future<void> _saveCycleTitle(int cycleId, String title) async {
    try {
      final updated = await _repository.editCycle(id: cycleId, title: title);
      if (!mounted) return;
      final page = _page;
      if (page == null) return;

      setState(() {
        _page = page.copyWith(
          cycles: page.cycles
              .map(
                (cycle) => cycle.id == cycleId
                    ? (updated ?? cycle.copyWith(title: title))
                    : cycle,
              )
              .toList(),
        );
      });
    } on PromoBonusException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
      rethrow;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.editPromoBonusCycleError)),
      );
      rethrow;
    }
  }

  void _openCycle(PromoBonusCycle cycle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PromoBonusCycleBatchesPage(cycle: cycle),
      ),
    );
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

  List<ClientsTourTarget> _tourTargets(List<PromoBonusCycle> items) {
    return [
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      ClientsTourTarget(id: 'filters', key: _toolbarKey, padding: 8),
      if (items.isNotEmpty)
        ClientsTourTarget(id: 'cycleCard', key: _cycleCardKey, padding: 8),
    ];
  }

  void _closeTour() {
    setState(() => _showTour = false);
  }

  void _continueTourToBatches(List<PromoBonusCycle> items) {
    if (items.isEmpty) {
      _closeTour();
      return;
    }

    final content = _tourContent;
    setState(() => _showTour = false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PromoBonusCycleBatchesPage(
          cycle: items.first,
          initialTourContent: content,
        ),
      ),
    );
  }

  List<PromoBonusCycle> _filteredCycles(List<PromoBonusCycle> cycles) {
    if (_dateFrom == null && _dateTo == null) return cycles;

    return cycles.where((cycle) {
      final local = cycle.createdAt.toLocal();
      if (_dateFrom != null) {
        final from = DateTime(
          _dateFrom!.year,
          _dateFrom!.month,
          _dateFrom!.day,
        );
        if (local.isBefore(from)) return false;
      }
      if (_dateTo != null) {
        final to = DateTime(
          _dateTo!.year,
          _dateTo!.month,
          _dateTo!.day,
          23,
          59,
          59,
        );
        if (local.isAfter(to)) return false;
      }
      return true;
    }).toList();
  }

  String _statusFilterLabel(PromoBonusStatusFilter filter) {
    return switch (filter) {
      PromoBonusStatusFilter.all => AppStrings.allFilter,
      PromoBonusStatusFilter.active => AppStrings.active,
      PromoBonusStatusFilter.complete => AppStrings.promoBonusComplete,
      PromoBonusStatusFilter.pending => AppStrings.promoBonusPending,
    };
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
        final items = _filteredCycles(page.cycles);
        final lastPage = resolvePaginationLastPage(
          lastPage: page.lastPage,
          total: page.total,
          perPage: _perPage,
        );
        final hasDateFilter = _dateFrom != null || _dateTo != null;
        final hasStatusFilter = _statusFilter != PromoBonusStatusFilter.all;

        return Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: KeyedSubtree(
                    key: _pageKey,
                    child: RefreshIndicator(
                      color: AppColors.teal,
                      backgroundColor: AppColors.navy,
                      onRefresh: () => _load(page: _currentPage),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding:
                            EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 8.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Toolbar(
                              key: _toolbarKey,
                              statusFilter: _statusFilter,
                              dateFilterActive: hasDateFilter,
                              tourLoading: _tourLoading,
                              onStatusChanged: _onStatusChanged,
                              onDateFilterTap: _openDateFilter,
                              onTourTap: _startTour,
                            ),
                            if (hasStatusFilter) ...[
                              SizedBox(height: 8.h),
                              _FilterChip(
                                label: _statusFilterLabel(_statusFilter),
                                onClear: () =>
                                    _onStatusChanged(PromoBonusStatusFilter.all),
                              ),
                            ],
                            if (hasDateFilter) ...[
                              SizedBox(height: 8.h),
                              _FilterChip(
                                label:
                                    '${DateLabels.rangeLabel(_dateFrom!)} — ${DateLabels.rangeLabel(_dateTo ?? _dateFrom!)}',
                                onClear: _clearDateFilter,
                              ),
                            ],
                            SizedBox(height: 12.h),
                            if (_loading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.teal,
                                  ),
                                ),
                              )
                            else if (items.isEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 48.h),
                                child: Text(
                                  AppStrings.noPromoBonusCycles,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _mutedText,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              )
                            else
                              for (var i = 0; i < items.length; i++) ...[
                                if (i > 0) SizedBox(height: 12.h),
                                if (i == 0)
                                  KeyedSubtree(
                                    key: _cycleCardKey,
                                    child: PromoBonusCycleCard(
                                      cycle: items[i],
                                      onOpen: () => _openCycle(items[i]),
                                      onSaveTitle: (title) =>
                                          _saveCycleTitle(items[i].id, title),
                                    ),
                                  )
                                else
                                  PromoBonusCycleCard(
                                    cycle: items[i],
                                    onOpen: () => _openCycle(items[i]),
                                    onSaveTitle: (title) =>
                                        _saveCycleTitle(items[i].id, title),
                                  ),
                              ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                FixedPaginationFooter(
                  pagination: AppPaginationBar(
                    currentPage: _currentPage,
                    lastPage: lastPage,
                    perPage: _perPage,
                    onPrevious: () => _goToPage(_currentPage - 1),
                    onNext: () => _goToPage(_currentPage + 1),
                    onPerPageChanged: _changePerPage,
                  ),
                ),
              ],
            ),
            if (_showTour && _tourContent != null)
              ClientsTourOverlay(
                targets: _tourTargets(items),
                content: _tourContent!,
                onClose: _closeTour,
                onLastNext: items.isEmpty
                    ? null
                    : () => _continueTourToBatches(items),
              ),
          ],
        );
      },
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    super.key,
    required this.statusFilter,
    required this.dateFilterActive,
    required this.tourLoading,
    required this.onStatusChanged,
    required this.onDateFilterTap,
    required this.onTourTap,
  });

  final PromoBonusStatusFilter statusFilter;
  final bool dateFilterActive;
  final bool tourLoading;
  final ValueChanged<PromoBonusStatusFilter> onStatusChanged;
  final VoidCallback onDateFilterTap;
  final VoidCallback onTourTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: appCardDecoration(
        borderRadius: BorderRadius.circular(_kHeaderRadius),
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
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kHeaderRadius),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 64.h,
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
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
              child: Row(
                children: [
                  Expanded(
                    child: _StatusDropdown(
                      selected: statusFilter,
                      onChanged: onStatusChanged,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  _IconBtn(
                    icon: Icons.calendar_month_outlined,
                    onTap: onDateFilterTap,
                    active: dateFilterActive,
                  ),
                  SizedBox(width: 4.w),
                  _IconBtn(
                    icon: Icons.help_outline_rounded,
                    onTap: onTourTap,
                    active: tourLoading,
                    enabled: !tourLoading,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  const _StatusDropdown({
    required this.selected,
    required this.onChanged,
  });

  final PromoBonusStatusFilter selected;
  final ValueChanged<PromoBonusStatusFilter> onChanged;

  String _labelFor(PromoBonusStatusFilter value) {
    return switch (value) {
      PromoBonusStatusFilter.all => AppStrings.allFilter,
      PromoBonusStatusFilter.active => AppStrings.active,
      PromoBonusStatusFilter.complete => AppStrings.promoBonusComplete,
      PromoBonusStatusFilter.pending => AppStrings.promoBonusPending,
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<PromoBonusStatusFilter>(
      onSelected: onChanged,
      color: const Color(0xFF12162B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      itemBuilder: (context) => [
        for (final value in PromoBonusStatusFilter.values)
          PopupMenuItem(
            value: value,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _labelFor(value),
                    style: TextStyle(
                      color: AppColors.white.withValues(
                        alpha: value == selected ? 1 : 0.75,
                      ),
                      fontSize: 12.sp,
                      fontWeight:
                          value == selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                if (value == selected)
                  Icon(Icons.check_rounded, color: AppColors.white, size: 16.sp),
              ],
            ),
          ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _labelFor(selected),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.85),
                  fontSize: 10.sp,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.white.withValues(alpha: 0.65),
              size: 14.sp,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.onClear,
  });

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.8),
                fontSize: 10.sp,
              ),
            ),
          ),
          Material(
            color: AppColors.accentRed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6.r),
            child: InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(6.r),
              child: Container(
                width: 22.w,
                height: 22.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: AppColors.accentRed.withValues(alpha: 0.28),
                  ),
                ),
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.accentRed.withValues(alpha: 0.9),
                  size: 12.sp,
                ),
              ),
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
    this.enabled = true,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final iconColor = active
        ? const Color(0xFF86EFAC)
        : AppColors.white.withValues(alpha: 0.92);
    final borderColor = active
        ? const Color(0xFF86EFAC).withValues(alpha: 0.35)
        : AppColors.white.withValues(alpha: 0.1);
    final bgColor = active
        ? const Color(0x1A22C55E)
        : AppColors.white.withValues(alpha: 0.04);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8.r),
        splashColor: AppColors.white.withValues(alpha: 0.06),
        highlightColor: AppColors.white.withValues(alpha: 0.03),
        child: Container(
          width: _kHeaderIconBox,
          height: _kHeaderIconBox,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: _kHeaderIconSize),
        ),
      ),
    );
  }
}
