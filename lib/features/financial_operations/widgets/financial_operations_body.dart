import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../home/widgets/app_pagination_bar.dart';
import '../../home/widgets/date_range_picker_dialog.dart';
import '../data/financial_operations_tour_repository.dart';
import '../data/financial_transactions_repository.dart';
import '../models/financial_transaction.dart';
import '../models/financial_transactions_filters.dart';
import 'transaction_card.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);

const double _kHeaderRadius = 16;
const double _kHeaderIconBox = 30;
const double _kHeaderIconSize = 15;

class FinancialOperationsBody extends StatefulWidget {
  const FinancialOperationsBody({super.key});

  @override
  State<FinancialOperationsBody> createState() => _FinancialOperationsBodyState();
}

class _FinancialOperationsBodyState extends State<FinancialOperationsBody> {
  final _repository = FinancialTransactionsRepository();
  final _tourRepository = FinancialOperationsTourRepository();

  final _pageKey = GlobalKey();
  final _balanceKey = GlobalKey();
  final _headerControlsKey = GlobalKey();
  final _transactionCardKey = GlobalKey();
  final _paginationKey = GlobalKey();

  FinancialTransactionsFilters _filters = FinancialTransactionsFilters.empty;
  bool _loading = true;
  String? _error;
  FinancialTransactionsPage? _page;
  int _currentPage = 1;
  int _perPage = 24;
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
      final result = await _repository.fetchHistory(
        page: page,
        perPage: _perPage,
        filters: _filters,
      );
      if (!mounted) return;
      setState(() {
        _page = result;
        _currentPage = result.currentPage == 0 ? page : result.currentPage;
        _loading = false;
      });
    } on FinancialTransactionsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadFinancialTransactionsError;
        _loading = false;
      });
    }
  }

  void _goToPage(int page) {
    if (_page == null) return;
    final lastPage = resolvePaginationLastPage(
      lastPage: _page!.lastPage,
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

  void _onDirectionChanged(TransactionDirectionFilter direction) {
    setState(() {
      _filters = _filters.copyWith(direction: direction);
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

  void _clearDirectionFilter() {
    setState(() {
      _filters = _filters.copyWith(clearDirection: true);
    });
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
        ClientsTourTarget(
          id: 'transactionCard',
          key: _transactionCardKey,
          padding: 8,
        ),
      ClientsTourTarget(id: 'quickStats', key: _balanceKey, padding: 10),
      ClientsTourTarget(
        id: 'headerControls',
        key: _headerControlsKey,
        padding: 8,
      ),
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
        final items = page.transactions;
        final lastPage = resolvePaginationLastPage(
          lastPage: page.lastPage,
          perPage: _perPage,
        );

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
                              balance: page.balance,
                              filters: _filters,
                              balanceKey: _balanceKey,
                              headerControlsKey: _headerControlsKey,
                              tourLoading: _tourLoading,
                              onTourTap: _startTour,
                              onDirectionChanged: _onDirectionChanged,
                              onDateFilterTap: _openDateFilter,
                              onClearDateFilter: _clearDateFilter,
                              onClearDirectionFilter: _clearDirectionFilter,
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
                                  AppStrings.noFinancialTransactions,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: _mutedText, fontSize: 14.sp),
                                ),
                              )
                            else
                              _TransactionsGrid(
                                transactions: items,
                                firstCardKey: _transactionCardKey,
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
                        perPage: _perPage,
                        onPrevious: () => _goToPage(_currentPage - 1),
                        onNext: () => _goToPage(_currentPage + 1),
                        onPerPageChanged: _changePerPage,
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
    required this.balance,
    required this.filters,
    required this.balanceKey,
    required this.headerControlsKey,
    required this.tourLoading,
    required this.onTourTap,
    required this.onDirectionChanged,
    required this.onDateFilterTap,
    required this.onClearDateFilter,
    required this.onClearDirectionFilter,
  });

  final String balance;
  final FinancialTransactionsFilters filters;
  final GlobalKey balanceKey;
  final GlobalKey headerControlsKey;
  final bool tourLoading;
  final VoidCallback onTourTap;
  final ValueChanged<TransactionDirectionFilter> onDirectionChanged;
  final VoidCallback onDateFilterTap;
  final VoidCallback onClearDateFilter;
  final VoidCallback onClearDirectionFilter;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      KeyedSubtree(
                        key: balanceKey,
                        child: _BalanceChip(balance: balance),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: KeyedSubtree(
                          key: headerControlsKey,
                          child: Row(
                            children: [
                              Expanded(
                                child: _DirectionDropdown(
                                  selected: filters.direction,
                                  onChanged: onDirectionChanged,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              _IconBtn(
                                icon: Icons.calendar_month_outlined,
                                onTap: onDateFilterTap,
                                active: filters.hasDateFilter,
                              ),
                              SizedBox(width: 4.w),
                              _IconBtn(
                                icon: Icons.help_outline_rounded,
                                onTap: onTourTap,
                                active: tourLoading,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (filters.hasDirectionFilter || filters.hasDateFilter) ...[
                    SizedBox(height: 8.h),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                    SizedBox(height: 8.h),
                    if (filters.hasDirectionFilter)
                      _FilterChip(
                        label: filters.directionChipLabel,
                        onClear: onClearDirectionFilter,
                      ),
                    if (filters.hasDirectionFilter && filters.hasDateFilter)
                      SizedBox(height: 6.h),
                    if (filters.hasDateFilter)
                      _FilterChip(
                        label: filters.dateChipLabel,
                        onClear: onClearDateFilter,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectionDropdown extends StatelessWidget {
  const _DirectionDropdown({
    required this.selected,
    required this.onChanged,
  });

  final TransactionDirectionFilter selected;
  final ValueChanged<TransactionDirectionFilter> onChanged;

  String _labelFor(TransactionDirectionFilter value) {
    return switch (value) {
      TransactionDirectionFilter.all => AppStrings.allFilter,
      TransactionDirectionFilter.deposit => AppStrings.depositLabel,
      TransactionDirectionFilter.withdraw => AppStrings.withdrawLabel,
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TransactionDirectionFilter>(
      onSelected: onChanged,
      color: const Color(0xFF12162B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      itemBuilder: (context) => [
        for (final value in TransactionDirectionFilter.values)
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
  const _FilterChip({required this.label, required this.onClear});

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

class _BalanceChip extends StatelessWidget {
  const _BalanceChip({required this.balance});

  final String balance;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.balance,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.55),
                fontSize: 11.sp,
              ),
            ),
            SizedBox(width: 4.w),
            Container(
              width: 5.w,
              height: 5.w,
              decoration: const BoxDecoration(
                color: Color(0xFF4ADE80),
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 4.w),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'USD',
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.65),
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    balance,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                    ),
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
        onTap: onTap,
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

class _TransactionsGrid extends StatelessWidget {
  const _TransactionsGrid({
    required this.transactions,
    required this.firstCardKey,
  });

  final List<FinancialTransaction> transactions;
  final GlobalKey firstCardKey;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    for (var i = 0; i < transactions.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: 10.h));

      final firstCard = TransactionCard(transaction: transactions[i]);
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: i == 0
                  ? KeyedSubtree(key: firstCardKey, child: firstCard)
                  : firstCard,
            ),
            if (i + 1 < transactions.length) ...[
              SizedBox(width: 10.w),
              Expanded(child: TransactionCard(transaction: transactions[i + 1])),
            ] else
              Expanded(child: SizedBox(height: 0, width: 0)),
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}
