import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/widgets/date_range_picker_dialog.dart';
import '../data/agency_country_flow_repository.dart';
import '../data/agency_statistics_repository.dart';
import '../models/agency_country_flow_stats.dart';
import '../models/agency_statistics.dart';
import '../models/timeline_filters.dart';

const Color _dialogBg = Color(0xFF0B0E1E);
const Color _cardBg = Color(0xFF12162B);
const Color _purple = Color(0xFF9333EA);
const Color _inColor = Color(0xFF247963);
const Color _inColorShine = Color(0xFF3A9A7E);
const Color _outColor = Color(0xFFE11D48);
const Color _outColorShine = Color(0xFFF43F5E);
const Color _mutedText = Color(0xFFB0B8C8);
const Color _orange = Color(0xFFF97316);
const Color _barTrack = Color(0xFF1E293B);

LinearGradient _chartGradient(Color base, Color shine) {
  return LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      base.withValues(alpha: 0.85),
      base,
      shine,
    ],
    stops: const [0.0, 0.55, 1.0],
  );
}

Future<void> showReferralTransferStatsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => const ReferralTransferStatsDialog(),
  );
}

class ReferralTransferStatsDialog extends StatefulWidget {
  const ReferralTransferStatsDialog({
    super.key,
    this.embedded = false,
    this.initialDetailed = false,
    this.onClose,
  });

  final bool embedded;
  final bool initialDetailed;
  final VoidCallback? onClose;

  @override
  State<ReferralTransferStatsDialog> createState() =>
      _ReferralTransferStatsDialogState();
}

class _ReferralTransferStatsDialogState
    extends State<ReferralTransferStatsDialog> {
  final _flowRepository = AgencyCountryFlowRepository();
  final _agencyRepository = AgencyStatisticsRepository();

  late DateTime _from;
  late DateTime _to;
  bool _detailed = false;
  AgencyCountryFlowStats? _flowStats;
  AgencyStatistics? _agencyStats;
  bool _loading = true;
  String? _flowError;
  String? _agencyError;

  @override
  void initState() {
    super.initState();
    _detailed = widget.initialDetailed;
    final now = DateTime.now();
    _from = DateTime(now.year, 1, 1);
    _to = DateTime(now.year, now.month, now.day);
    _load();
  }

  @override
  void didUpdateWidget(covariant ReferralTransferStatsDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDetailed != widget.initialDetailed &&
        widget.initialDetailed != _detailed) {
      setState(() => _detailed = widget.initialDetailed);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _flowError = null;
      _agencyError = null;
    });

    await Future.wait([
      _loadFlow(),
      _loadAgency(),
    ]);

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadFlow() async {
    try {
      final stats = await _flowRepository.fetch(from: _from, to: _to);
      if (!mounted) return;
      setState(() {
        _flowStats = stats;
        _flowError = null;
      });
    } on AgencyCountryFlowException catch (e) {
      if (!mounted) return;
      setState(() {
        _flowError = e.message;
        _flowStats = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _flowError = AppStrings.loadCountryFlowStatsError;
        _flowStats = null;
      });
    }
  }

  Future<void> _loadAgency() async {
    try {
      final stats = await _agencyRepository.fetch(from: _from, to: _to);
      if (!mounted) return;
      setState(() {
        _agencyStats = stats;
        _agencyError = null;
      });
    } on AgencyStatisticsException catch (e) {
      if (!mounted) return;
      setState(() {
        _agencyError = e.message;
        _agencyStats = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _agencyError = AppStrings.loadAgencyStatsError;
        _agencyStats = null;
      });
    }
  }

  Future<void> _pickDateRange() async {
    final range = await showAppDateRangePicker(
      context,
      initialFrom: _from,
      initialTo: _to,
    );
    if (range == null || !mounted) return;
    setState(() {
      _from = range.start;
      _to = range.end;
    });
    await _load();
  }

  String _rangeLabel() {
    return '${AppStrings.fromShort}: ${TimelineFilters.displayChipDate(_from)}  '
        '${AppStrings.toShort}: ${TimelineFilters.displayChipDate(_to)}';
  }

  void _closeDialog() {
    if (widget.onClose != null) {
      widget.onClose!();
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final content = ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 0.92.sh),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
                child: Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 34.w,
                          height: 34.w,
                          decoration: BoxDecoration(
                            color: _purple.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: _purple.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Icon(
                            Icons.schedule_rounded,
                            color: _purple,
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          AppStrings.referralTransferStatsTitle,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _closeDialog,
                      icon: const Icon(Icons.close, color: AppColors.white),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ViewToggle(
                      detailed: _detailed,
                      onChanged: (value) =>
                          setState(() => _detailed = value),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Material(
                          color: AppColors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                          child: InkWell(
                            onTap: _pickDateRange,
                            borderRadius: BorderRadius.circular(8.r),
                            child: Container(
                              width: 32.w,
                              height: 32.w,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Icon(
                                Icons.calendar_month_outlined,
                                color: AppColors.white,
                                size: 16.sp,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Text(
                              _rangeLabel(),
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.8),
                                fontSize: 10.sp,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Flexible(child: _buildBody()),
            ],
          ),
        );

        if (widget.embedded) {
          return Material(
            color: _dialogBg,
            borderRadius: BorderRadius.circular(20.r),
            clipBehavior: Clip.antiAlias,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
              ),
              child: content,
            ),
          );
        }

        return Dialog(
          backgroundColor: _dialogBg,
          insetPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
          ),
          child: content,
        );
      },
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.teal),
        ),
      );
    }

    if (_detailed) {
      if (_agencyError != null && _agencyStats == null) {
        return _ErrorBody(message: _agencyError!, onRetry: _load);
      }
      if (_agencyStats == null) {
        return Center(
          child: Text(
            AppStrings.noTimelineEntries,
            style: TextStyle(color: _mutedText, fontSize: 13.sp),
          ),
        );
      }
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
        child: _DetailedAgencyView(stats: _agencyStats!),
      );
    }

    if (_flowError != null && _flowStats == null) {
      return _ErrorBody(message: _flowError!, onRetry: _load);
    }

    final stats = _flowStats;
    if (stats == null || stats.countries.isEmpty) {
      return Center(
        child: Text(
          AppStrings.noTimelineEntries,
          style: TextStyle(color: _mutedText, fontSize: 13.sp),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
      child: _GeneralView(stats: stats),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: _mutedText, fontSize: 13.sp),
          ),
          SizedBox(height: 12.h),
          TextButton(onPressed: onRetry, child: Text(AppStrings.retry)),
        ],
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({
    required this.detailed,
    required this.onChanged,
  });

  final bool detailed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleChip(
              label: AppStrings.generalView,
              selected: !detailed,
              onTap: () => onChanged(false),
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: _ToggleChip(
              label: AppStrings.detailedView,
              selected: detailed,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF243B7A) : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? AppColors.white
                : AppColors.white.withValues(alpha: 0.45),
            fontSize: 11.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _GeneralView extends StatelessWidget {
  const _GeneralView({required this.stats});

  final AgencyCountryFlowStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatsCard(
          title: AppStrings.inOutByCountry,
          child: _CountryBarChart(stats: stats),
        ),
        SizedBox(height: 12.h),
        _StatsCard(
          title: AppStrings.totalInOut,
          child: _TotalDonutChart(stats: stats),
        ),
      ],
    );
  }
}

class _DetailedAgencyView extends StatefulWidget {
  const _DetailedAgencyView({required this.stats});

  final AgencyStatistics stats;

  @override
  State<_DetailedAgencyView> createState() => _DetailedAgencyViewState();
}

class _DetailedAgencyViewState extends State<_DetailedAgencyView> {
  ClientStatCategory _clientCategory = ClientStatCategory.total;
  AccountStatMode _accountMode = AccountStatMode.inFlow;
  AccountInSubCategory _inSubCategory = AccountInSubCategory.initial;
  AccountOutSubCategory _outSubCategory = AccountOutSubCategory.transfer;

  @override
  Widget build(BuildContext context) {
    final clients = widget.stats.clients;
    final accounts = widget.stats.accounts;
    final clientBucket = clients.bucketFor(_clientCategory);
    final accountBucket = _selectedAccountBucket(accounts);
    final accountTitle = _selectedAccountTitle();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailedSection(
          title: AppStrings.referralBadge,
          accent: _orange,
          chips: [
            _DetailFilterChip(
              label: AppStrings.clientsTotalLabel,
              value: '${clients.total.total}',
              selected: _clientCategory == ClientStatCategory.total,
              accent: _orange,
              onTap: () => setState(
                () => _clientCategory = ClientStatCategory.total,
              ),
            ),
            _DetailFilterChip(
              label: AppStrings.clientsApprovedLabel,
              value: '${clients.approved.total}',
              selected: _clientCategory == ClientStatCategory.approved,
              accent: _orange,
              onTap: () => setState(
                () => _clientCategory = ClientStatCategory.approved,
              ),
            ),
            _DetailFilterChip(
              label: AppStrings.clientsBonusLabel,
              value: '${clients.bonus.total}',
              selected: _clientCategory == ClientStatCategory.bonus,
              accent: _orange,
              onTap: () => setState(
                () => _clientCategory = ClientStatCategory.bonus,
              ),
            ),
            _DetailFilterChip(
              label: AppStrings.clientsRejectedLabel,
              value: '${clients.rejected.total}',
              selected: _clientCategory == ClientStatCategory.rejected,
              accent: _orange,
              onTap: () => setState(
                () => _clientCategory = ClientStatCategory.rejected,
              ),
            ),
          ],
          detailCard: _CountryBreakdownCard(
            title: _clientCategoryTitle(_clientCategory),
            total: clientBucket.total,
            countries: clientBucket.countries,
            accent: _orange,
          ),
        ),
        SizedBox(height: 12.h),
        _DetailedSection(
          title: AppStrings.newOrTransferredAccounts,
          accent: _inColor,
          chips: [
            _DetailFilterChip(
              label: AppStrings.netLabel,
              value: AppStrings.netValueLabel(accounts.net.total),
              selected: _accountMode == AccountStatMode.net,
              accent: _inColor,
              onTap: () => setState(() => _accountMode = AccountStatMode.net),
            ),
            _DetailFilterChip(
              label: AppStrings.timelineIn,
              value: '${accounts.inStats.totalIn.total}',
              selected: _accountMode == AccountStatMode.inFlow,
              accent: _inColor,
              onTap: () =>
                  setState(() => _accountMode = AccountStatMode.inFlow),
            ),
            _DetailFilterChip(
              label: AppStrings.timelineOut,
              value: '${accounts.outStats.totalOut.total}',
              selected: _accountMode == AccountStatMode.outFlow,
              accent: _outColor,
              onTap: () =>
                  setState(() => _accountMode = AccountStatMode.outFlow),
            ),
            if (_accountMode == AccountStatMode.inFlow) ...[
              _DetailFilterChip(
                label: AppStrings.accountsInitialLabel,
                value: '${accounts.inStats.initial.total}',
                selected: _inSubCategory == AccountInSubCategory.initial,
                accent: _inColor,
                onTap: () => setState(
                  () => _inSubCategory = AccountInSubCategory.initial,
                ),
              ),
              _DetailFilterChip(
                label: AppStrings.accountsSecondaryLabel,
                value: '${accounts.inStats.secondary.total}',
                selected: _inSubCategory == AccountInSubCategory.secondary,
                accent: _inColor,
                onTap: () => setState(
                  () => _inSubCategory = AccountInSubCategory.secondary,
                ),
              ),
              _DetailFilterChip(
                label: AppStrings.accountsTransferLabel,
                value: '${accounts.inStats.transfer.total}',
                selected: _inSubCategory == AccountInSubCategory.transfer,
                accent: _inColor,
                onTap: () => setState(
                  () => _inSubCategory = AccountInSubCategory.transfer,
                ),
              ),
              _DetailFilterChip(
                label: AppStrings.totalIn,
                value: '${accounts.inStats.totalIn.total}',
                selected: _inSubCategory == AccountInSubCategory.totalIn,
                accent: _inColor,
                onTap: () => setState(
                  () => _inSubCategory = AccountInSubCategory.totalIn,
                ),
              ),
            ] else if (_accountMode == AccountStatMode.outFlow) ...[
              _DetailFilterChip(
                label: AppStrings.accountsTransferLabel,
                value: '${accounts.outStats.transfer.total}',
                selected: _outSubCategory == AccountOutSubCategory.transfer,
                accent: _outColor,
                onTap: () => setState(
                  () => _outSubCategory = AccountOutSubCategory.transfer,
                ),
              ),
              _DetailFilterChip(
                label: AppStrings.accountsTotalOutLabel,
                value: '${accounts.outStats.totalOut.total}',
                selected: _outSubCategory == AccountOutSubCategory.totalOut,
                accent: _outColor,
                onTap: () => setState(
                  () => _outSubCategory = AccountOutSubCategory.totalOut,
                ),
              ),
            ],
          ],
          detailCard: _CountryBreakdownCard(
            title: accountTitle,
            total: accountBucket.total,
            countries: accountBucket.countries,
            accent: _accountAccent(),
          ),
        ),
      ],
    );
  }

  StatBucket _selectedAccountBucket(AccountsStatistics accounts) {
    return switch (_accountMode) {
      AccountStatMode.net => accounts.net,
      AccountStatMode.inFlow => accounts.inStats.bucketFor(_inSubCategory),
      AccountStatMode.outFlow => accounts.outStats.bucketFor(_outSubCategory),
    };
  }

  String _selectedAccountTitle() {
    return switch (_accountMode) {
      AccountStatMode.net => AppStrings.netLabel,
      AccountStatMode.inFlow => _inSubCategoryTitle(_inSubCategory),
      AccountStatMode.outFlow => _outSubCategoryTitle(_outSubCategory),
    };
  }

  Color _accountAccent() {
    return _accountMode == AccountStatMode.outFlow ? _outColor : _inColor;
  }

  String _clientCategoryTitle(ClientStatCategory category) {
    return switch (category) {
      ClientStatCategory.total => AppStrings.clientsTotalLabel,
      ClientStatCategory.approved => AppStrings.clientsApprovedLabel,
      ClientStatCategory.bonus => AppStrings.clientsBonusLabel,
      ClientStatCategory.rejected => AppStrings.clientsRejectedLabel,
    };
  }

  String _inSubCategoryTitle(AccountInSubCategory category) {
    return switch (category) {
      AccountInSubCategory.initial => AppStrings.accountsInitialLabel,
      AccountInSubCategory.secondary => AppStrings.accountsSecondaryLabel,
      AccountInSubCategory.transfer => AppStrings.accountsTransferLabel,
      AccountInSubCategory.totalIn => AppStrings.totalIn,
    };
  }

  String _outSubCategoryTitle(AccountOutSubCategory category) {
    return switch (category) {
      AccountOutSubCategory.transfer => AppStrings.accountsTransferLabel,
      AccountOutSubCategory.totalOut => AppStrings.accountsTotalOutLabel,
    };
  }
}

class _DetailedSection extends StatelessWidget {
  const _DetailedSection({
    required this.title,
    required this.accent,
    required this.chips,
    required this.detailCard,
  });

  final String title;
  final Color accent;
  final List<_DetailFilterChip> chips;
  final Widget detailCard;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 3.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: chips,
          ),
          SizedBox(height: 10.h),
          detailCard,
        ],
      ),
    );
  }
}

class _DetailFilterChip extends StatelessWidget {
  const _DetailFilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: 72.w),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.18)
              : AppColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.45)
                : AppColors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? accent
                    : AppColors.white.withValues(alpha: 0.55),
                fontSize: 9.sp,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              value,
              style: TextStyle(
                color: selected ? AppColors.white : _mutedText,
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryBreakdownCard extends StatelessWidget {
  const _CountryBreakdownCard({
    required this.title,
    required this.total,
    required this.countries,
    required this.accent,
  });

  final String title;
  final int total;
  final List<CountryCount> countries;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final maxCount = countries.fold<int>(
      0,
      (max, item) => item.count > max ? item.count : max,
    );

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 3.w,
                      height: 14.h,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(2.r),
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
                if (countries.isEmpty) ...[
                  SizedBox(height: 10.h),
                  Text(
                    AppStrings.noTimelineEntries,
                    style: TextStyle(
                      color: _mutedText,
                      fontSize: 10.sp,
                    ),
                  ),
                ] else ...[
                  SizedBox(height: 10.h),
                  for (var i = 0; i < countries.length; i++) ...[
                    if (i > 0) SizedBox(height: 8.h),
                    _CountryBarRow(
                      country: countries[i].country,
                      count: countries[i].count,
                      maxCount: maxCount,
                      accent: accent,
                    ),
                  ],
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            width: 38.w,
            height: 38.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Text(
              '$total',
              style: TextStyle(
                color: accent,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryBarRow extends StatelessWidget {
  const _CountryBarRow({
    required this.country,
    required this.count,
    required this.maxCount,
    required this.accent,
  });

  final String country;
  final int count;
  final int maxCount;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final progress = maxCount <= 0 ? 0.0 : count / maxCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              country,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.75),
                fontSize: 10.sp,
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5.h,
            backgroundColor: _barTrack,
            color: accent,
          ),
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class _CountryBarChart extends StatelessWidget {
  const _CountryBarChart({required this.stats});

  final AgencyCountryFlowStats stats;

  @override
  Widget build(BuildContext context) {
    final countries = stats.countries;
    final maxValue = countries.fold<int>(
      0,
      (max, item) {
        final peak = math.max(item.inCount, item.outCount);
        return peak > max ? peak : max;
      },
    );
    final maxY = (maxValue + 1).toDouble().clamp(2.0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _SummaryBadge(
              label: AppStrings.inOutSummary(stats.totalIn),
              color: _inColor,
            ),
            SizedBox(width: 6.w),
            _SummaryBadge(
              label: AppStrings.outSummary(stats.totalOut),
              color: _outColor,
            ),
            const Spacer(),
            _LegendDot(color: _inColor, label: AppStrings.timelineIn),
            SizedBox(width: 8.w),
            _LegendDot(color: _outColor, label: AppStrings.timelineOut),
          ],
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 180.h,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              minY: 0,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY <= 5 ? 1 : (maxY / 5).ceilToDouble(),
                getDrawingHorizontalLine: (_) => FlLine(
                  color: AppColors.white.withValues(alpha: 0.08),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24.w,
                    getTitlesWidget: (value, meta) {
                      if (value % 1 != 0) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        value.toInt().toString(),
                        style: TextStyle(color: _mutedText, fontSize: 9.sp),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28.h,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= countries.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(top: 6.h),
                        child: Text(
                          countries[index].country,
                          style: TextStyle(color: _mutedText, fontSize: 9.sp),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < countries.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: countries[i].inCount.toDouble(),
                        width: 10.w,
                        gradient: _chartGradient(_inColor, _inColorShine),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3.r),
                        ),
                      ),
                      BarChartRodData(
                        toY: countries[i].outCount.toDouble(),
                        width: 10.w,
                        gradient: _chartGradient(_outColor, _outColorShine),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3.r),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TotalDonutChart extends StatelessWidget {
  const _TotalDonutChart({required this.stats});

  final AgencyCountryFlowStats stats;

  @override
  Widget build(BuildContext context) {
    final totalIn = stats.totalIn;
    final totalOut = stats.totalOut;
    final grandTotal = stats.grandTotal;

    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _SummaryBadge(
            label: AppStrings.inPercent(stats.inPercentage),
            color: _inColor,
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          height: 118.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 0,
                  centerSpaceRadius: 32.r,
                  startDegreeOffset: -90,
                  borderData: FlBorderData(show: false),
                  sections: [
                    if (totalIn > 0)
                      PieChartSectionData(
                        value: totalIn.toDouble(),
                        gradient: _chartGradient(_inColor, _inColorShine),
                        radius: 38.r,
                        showTitle: false,
                      ),
                    if (totalOut > 0)
                      PieChartSectionData(
                        value: totalOut.toDouble(),
                        gradient: _chartGradient(_outColor, _outColorShine),
                        radius: 38.r,
                        showTitle: false,
                      ),
                    if (grandTotal <= 0)
                      PieChartSectionData(
                        value: 1,
                        color: AppColors.white.withValues(alpha: 0.08),
                        radius: 38.r,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.total,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.55),
                      fontSize: 9.sp,
                    ),
                  ),
                  Text(
                    '$grandTotal',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(
              color: _inColor,
              label: AppStrings.inPercent(stats.inPercentage),
            ),
            SizedBox(width: 16.w),
            _LegendDot(
              color: _outColor,
              label: AppStrings.outPercent(stats.outPercentage),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7.w,
          height: 7.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.45),
                blurRadius: 4,
                spreadRadius: 0.5,
              ),
            ],
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.65),
            fontSize: 9.sp,
          ),
        ),
      ],
    );
  }
}
