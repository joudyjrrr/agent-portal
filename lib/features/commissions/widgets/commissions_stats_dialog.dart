import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/commission_stats_repository.dart';
import '../models/commission_lots_stats.dart';
import '../models/commission_statistics.dart';

const Color _dialogBg = Color(0xFF0B0E1E);
const Color _cardBg = Color(0xFF12162B);
const Color _chartBg = Color(0xFF0A1628);
const Color _cyan = Color(0xFF22D3EE);
const Color _green = Color(0xFF22C55E);
const Color _gold = Color(0xFFF59E0B);
const Color _symbolPurple = Color(0xFF4338CA);
const Color _mutedText = Color(0xFFB0B8C8);

Future<void> showCommissionsStatsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => const CommissionsStatsDialog(),
  );
}

class CommissionsStatsDialog extends StatefulWidget {
  const CommissionsStatsDialog({
    super.key,
    this.embedded = false,
    this.initialTabIndex = 0,
    this.onClose,
  });

  final bool embedded;
  final int initialTabIndex;
  final VoidCallback? onClose;

  @override
  State<CommissionsStatsDialog> createState() => _CommissionsStatsDialogState();
}

class _CommissionsStatsDialogState extends State<CommissionsStatsDialog> {
  final _repository = CommissionStatsRepository();

  CommissionStatsTimeframe _timeframe = CommissionStatsTimeframe.months;
  late int _tabIndex;
  int _page = 1;
  CommissionStatsPage? _stats;
  CommissionLotsStats? _lotsStats;
  bool _loading = true;
  bool _lotsLoading = false;
  String? _error;
  String? _lotsError;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex;
    _loadCommissions();
    if (_tabIndex == 1) {
      _loadLots();
    }
  }

  @override
  void didUpdateWidget(covariant CommissionsStatsDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTabIndex != widget.initialTabIndex &&
        widget.initialTabIndex != _tabIndex) {
      _onTabChanged(widget.initialTabIndex);
    }
  }

  Future<void> _loadCommissions() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final stats = await _repository.fetch(
        timeframe: _timeframe,
        page: _page,
      );
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } on CommissionStatsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadCommissionStatsError;
        _loading = false;
      });
    }
  }

  void _onTimeframeChanged(CommissionStatsTimeframe timeframe) {
    if (_timeframe == timeframe) return;
    setState(() {
      _timeframe = timeframe;
      _page = 1;
    });
    _loadCommissions();
  }

  Future<void> _loadLots() async {
    setState(() {
      _lotsLoading = true;
      _lotsError = null;
    });

    try {
      final stats = await _repository.fetchLots();
      if (!mounted) return;
      setState(() {
        _lotsStats = stats;
        _lotsLoading = false;
      });
    } on CommissionStatsException catch (e) {
      if (!mounted) return;
      setState(() {
        _lotsError = e.message;
        _lotsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _lotsError = AppStrings.loadCommissionStatsError;
        _lotsLoading = false;
      });
    }
  }

  void _onTabChanged(int index) {
    setState(() => _tabIndex = index);
    if (index == 1 && _lotsStats == null && !_lotsLoading) {
      _loadLots();
    }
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
              _Header(onClose: _closeDialog),
              _Tabs(
                index: _tabIndex,
                onChanged: _onTabChanged,
              ),
              if (_tabIndex == 0) ...[
                SizedBox(height: 10.h),
                _TimeframeRow(
                  selected: _timeframe,
                  onChanged: _onTimeframeChanged,
                ),
              ],
              SizedBox(height: 12.h),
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
    if (_tabIndex == 1) {
      return _buildLotsTab();
    }

    if (_loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.teal),
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: _mutedText, fontSize: 13.sp),
            ),
            SizedBox(height: 12.h),
            TextButton(onPressed: _loadCommissions, child: Text(AppStrings.retry)),
          ],
        ),
      );
    }

    final stats = _stats!;
    final points = stats.points;
    if (points.isEmpty) {
      return Center(
        child: Text(
          AppStrings.noCommissions,
          style: TextStyle(color: _mutedText, fontSize: 13.sp),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatsCard(
            title: AppStrings.lotStatistics,
            legend: [
              _LegendItem(color: _green, label: AppStrings.totalLotLabel),
              _LegendItem(color: _cyan, label: AppStrings.fundedLotLabel),
            ],
            footerPage: stats.currentPage,
            footerTotal: stats.totalPages == 0 ? 1 : stats.totalPages,
            child: _LotBarChart(points: points),
          ),
          SizedBox(height: 12.h),
          _StatsCard(
            title: AppStrings.commissionStatisticsTitle,
            legend: [
              _LegendItem(
                color: _cyan,
                label: AppStrings.totalCommissionLabel,
              ),
            ],
            badge: '\$${_formatAmount(stats.totalCommissionSum)}',
            footerPage: stats.currentPage,
            footerTotal: stats.totalPages == 0 ? 1 : stats.totalPages,
            child: _CommissionLineChart(points: points),
          ),
        ],
      ),
    );
  }

  Widget _buildLotsTab() {
    if (_lotsLoading && _lotsStats == null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.teal),
        ),
      );
    }

    if (_lotsError != null && _lotsStats == null) {
      return Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _lotsError!,
              textAlign: TextAlign.center,
              style: TextStyle(color: _mutedText, fontSize: 13.sp),
            ),
            SizedBox(height: 12.h),
            TextButton(onPressed: _loadLots, child: Text(AppStrings.retry)),
          ],
        ),
      );
    }

    final stats = _lotsStats;
    if (stats == null) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TopClientsCard(clients: stats.clients),
          SizedBox(height: 12.h),
          _TopSymbolsCard(stats: stats),
        ],
      ),
    );
  }

  String _formatAmount(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 8.h),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: AppColors.white),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const Spacer(),
          Text(
            AppStrings.commissionsStatistics,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: _cyan.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: _cyan.withValues(alpha: 0.45)),
            ),
            child: Icon(
              Icons.pie_chart_outline_rounded,
              color: _cyan,
              size: 18.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: AppStrings.commissionsAndLots,
              selected: index == 0,
              onTap: () => onChanged(0),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: _TabButton(
              label: AppStrings.topPairsAndClients,
              selected: index == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.white.withValues(alpha: 0.08)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: selected
                  ? AppColors.white.withValues(alpha: 0.18)
                  : AppColors.white.withValues(alpha: 0.06),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: selected ? 1 : 0.55),
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeframeRow extends StatelessWidget {
  const _TimeframeRow({
    required this.selected,
    required this.onChanged,
  });

  final CommissionStatsTimeframe selected;
  final ValueChanged<CommissionStatsTimeframe> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (CommissionStatsTimeframe.days, AppStrings.timeframeDay),
      (CommissionStatsTimeframe.weeks, AppStrings.timeframeWeek),
      (CommissionStatsTimeframe.months, AppStrings.timeframeMonth),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: _TimeframeSegment(
                  label: item.$2,
                  selected: selected == item.$1,
                  onTap: () => onChanged(item.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeframeSegment extends StatelessWidget {
  const _TimeframeSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: selected ? _cyan.withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(8.r),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? _cyan : AppColors.white.withValues(alpha: 0.45),
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.title,
    required this.legend,
    required this.child,
    required this.footerPage,
    required this.footerTotal,
    this.badge,
  });

  final String title;
  final List<_LegendItem> legend;
  final Widget child;
  final int footerPage;
  final int footerTotal;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (badge != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: _cyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: _cyan.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        color: _cyan,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 6.h,
            alignment: WrapAlignment.end,
            children: legend,
          ),
          SizedBox(height: 10.h),
          child,
          SizedBox(height: 10.h),
          _CardFooter(page: footerPage, total: footerTotal),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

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
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5.w),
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

class _CardFooter extends StatelessWidget {
  const _CardFooter({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Text(
            AppStrings.pageIndicator(page, total),
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.7),
              fontSize: 9.sp,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Container(
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(99),
            ),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: page / total,
              child: Container(
                decoration: BoxDecoration(
                  color: _cyan,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LotBarChart extends StatelessWidget {
  const _LotBarChart({required this.points});

  final List<CommissionStatsPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<double>(0, (max, point) {
      return math.max(max, math.max(point.totalVolume, point.fundedVolume));
    });
    final maxY = _niceMaxY(maxValue);
    final interval = _niceInterval(maxY);
    final chartWidth = math.max(points.length * 42.0, 220.w);

    return Container(
      height: 170.h,
      padding: EdgeInsets.fromLTRB(4.w, 8.h, 4.w, 0),
      decoration: BoxDecoration(
        color: _chartBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: LocaleController.instance.isArabic,
        child: SizedBox(
          width: chartWidth,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              minY: 0,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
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
                    interval: interval,
                    getTitlesWidget: (value, meta) {
                      if (value == 0 || value > maxY) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        value.toInt().toString(),
                        style: TextStyle(
                          color: _mutedText,
                          fontSize: 8.sp,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24.h,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          points[index].chartLabel,
                          style: TextStyle(
                            color: _mutedText,
                            fontSize: 8.sp,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < points.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: points[i].totalVolume,
                        width: 8.w,
                        color: _green,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3.r),
                        ),
                      ),
                      BarChartRodData(
                        toY: points[i].fundedVolume,
                        width: 8.w,
                        color: _cyan,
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
      ),
    );
  }
}

class _CommissionLineChart extends StatelessWidget {
  const _CommissionLineChart({required this.points});

  final List<CommissionStatsPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<double>(
      0,
      (max, point) => math.max(max, point.totalCommission),
    );
    final maxY = _niceMaxY(maxValue);
    final interval = _niceInterval(maxY);
    final chartWidth = math.max(points.length * 52.0, 220.w);

    return Container(
      height: 190.h,
      padding: EdgeInsets.fromLTRB(4.w, 12.h, 4.w, 0),
      decoration: BoxDecoration(
        color: _chartBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: LocaleController.instance.isArabic,
        child: SizedBox(
          width: chartWidth,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: AppColors.white.withValues(alpha: 0.08),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22.h,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      final amount = points[index].totalCommission;
                      if (amount <= 0) return const SizedBox.shrink();
                      return Text(
                        '\$${_formatCompact(amount)}',
                        style: TextStyle(
                          color: _cyan,
                          fontSize: 8.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28.w,
                    interval: interval,
                    getTitlesWidget: (value, meta) {
                      if (value == 0 || value > maxY) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        value.toInt().toString(),
                        style: TextStyle(
                          color: _mutedText,
                          fontSize: 8.sp,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24.h,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          points[index].chartLabel,
                          style: TextStyle(
                            color: _mutedText,
                            fontSize: 8.sp,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: const LineTouchData(enabled: false),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < points.length; i++)
                      FlSpot(i.toDouble(), points[i].totalCommission),
                  ],
                  color: _cyan,
                  barWidth: 2.5,
                  isCurved: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: _cyan,
                        strokeWidth: 2,
                        strokeColor: _cyan.withValues(alpha: 0.35),
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        _cyan.withValues(alpha: 0.25),
                        _cyan.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

double _niceMaxY(double maxValue) {
  if (maxValue <= 0) return 7;
  if (maxValue <= 35) {
    return (math.max(7, ((maxValue / 7).ceil() * 7))).toDouble();
  }
  if (maxValue <= 150) {
    return (math.max(10, ((maxValue / 10).ceil() * 10))).toDouble();
  }
  return (math.max(20, ((maxValue / 20).ceil() * 20))).toDouble();
}

double _niceInterval(double maxY) {
  if (maxY <= 35) return 7;
  if (maxY <= 150) return maxY / 5;
  return maxY / 5;
}

String _formatCompact(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

String _formatLot(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(1);
  }
  return value.toStringAsFixed(2);
}

const List<Color> _symbolColors = [_cyan, _symbolPurple, _green, _gold];

class _TopClientsCard extends StatelessWidget {
  const _TopClientsCard({required this.clients});

  final List<TopClientStat> clients;

  @override
  Widget build(BuildContext context) {
    final maxRank = clients.isEmpty
        ? 1
        : clients.map((c) => c.rank).reduce(math.max);

    return _PanelCard(
      title: AppStrings.topClientsByVolume,
      child: clients.isEmpty
          ? Text(
              AppStrings.noCommissions,
              style: TextStyle(color: _mutedText, fontSize: 12.sp),
            )
          : Column(
              children: [
                for (var i = 0; i < clients.length; i++) ...[
                  if (i > 0) SizedBox(height: 12.h),
                  _TopClientRow(
                    client: clients[i],
                    progress: (maxRank - clients[i].rank + 1) / maxRank,
                  ),
                ],
              ],
            ),
    );
  }
}

class _TopClientRow extends StatelessWidget {
  const _TopClientRow({required this.client, required this.progress});

  final TopClientStat client;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final isFirst = client.rank == 1;
    final barColor = isFirst ? _gold : AppColors.white.withValues(alpha: 0.25);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _RankBadge(rank: client.rank, highlighted: isFirst),
              SizedBox(width: 8.w),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        client.clientName,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _ClientAvatar(initials: client.initials),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress.clamp(0.08, 1.0),
            minHeight: 8.h,
            backgroundColor: AppColors.white.withValues(alpha: 0.08),
            color: barColor,
          ),
        ),
      ],
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank, required this.highlighted});

  final int rank;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.w,
      height: 28.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted
            ? _gold.withValues(alpha: 0.18)
            : AppColors.white.withValues(alpha: 0.08),
        shape: BoxShape.circle,
        border: Border.all(
          color: highlighted
              ? _gold.withValues(alpha: 0.55)
              : AppColors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Text(
        '$rank',
        style: TextStyle(
          color: highlighted ? _gold : AppColors.white.withValues(alpha: 0.7),
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ClientAvatar extends StatelessWidget {
  const _ClientAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.w,
      height: 28.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.white.withValues(alpha: 0.85),
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TopSymbolsCard extends StatelessWidget {
  const _TopSymbolsCard({required this.stats});

  final CommissionLotsStats stats;

  @override
  Widget build(BuildContext context) {
    final symbols = stats.symbols;
    final totalLot = stats.totalSymbolLot;
    final top = stats.topSymbol;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 18.h),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: symbols.isEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.mostTradedPairs,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  AppStrings.noCommissions,
                  style: TextStyle(color: _mutedText, fontSize: 12.sp),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.mostTradedPairs,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 24.h),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Center(
                    child: _SymbolsDonut(
                      symbols: symbols,
                      topSymbol: top,
                    ),
                  ),
                ),
                SizedBox(height: 26.h),
                for (var i = 0; i < symbols.length; i++) ...[
                  if (i > 0) SizedBox(height: 14.h),
                  _SymbolRow(
                    symbol: symbols[i],
                    color: _symbolColors[i % _symbolColors.length],
                    percent: totalLot <= 0
                        ? 0
                        : (symbols[i].totalLot / totalLot) * 100,
                  ),
                ],
              ],
            ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16.r),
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
          SizedBox(height: 14.h),
          child,
        ],
      ),
    );
  }
}

class _SymbolsDonut extends StatelessWidget {
  const _SymbolsDonut({
    required this.symbols,
    required this.topSymbol,
  });

  final List<TopSymbolStat> symbols;
  final TopSymbolStat? topSymbol;

  @override
  Widget build(BuildContext context) {
    const chartSize = 50.0;
    final scaledSize = chartSize.w;
    final outerRadius = (scaledSize / 2) - 1.r;
    final ring = 9.r;
    final innerRadius = 40.r;
    final total = symbols.fold<double>(0, (sum, item) => sum + item.totalLot);

    return SizedBox(
      width: scaledSize,
      height: scaledSize,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.hardEdge,
        children: [
          if (total <= 0)
            SizedBox(
              width: scaledSize,
              height: scaledSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.08),
                    width: ring,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              width: scaledSize,
              height: scaledSize,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 0,
                  centerSpaceRadius: innerRadius,
                  startDegreeOffset: -90,
                  borderData: FlBorderData(show: false),
                  sections: [
                    for (var i = 0; i < symbols.length; i++)
                      if (symbols[i].totalLot > 0)
                        PieChartSectionData(
                          value: symbols[i].totalLot,
                          color: _symbolColors[i % _symbolColors.length],
                          radius: outerRadius,
                          showTitle: false,
                          borderSide: BorderSide.none,
                        ),
                  ],
                ),
              ),
            ),
          Container(
            width: innerRadius * 2,
            height: innerRadius * 2,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _cardBg,
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.topPair,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.55),
                    fontSize: 7.sp,
                  ),
                ),
                if (topSymbol != null) ...[
                  SizedBox(height: 1.h),
                  Text(
                    topSymbol!.symbol,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _formatLot(topSymbol!.totalLot),
                    style: TextStyle(
                      color: _cyan,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SymbolRow extends StatelessWidget {
  const _SymbolRow({
    required this.symbol,
    required this.color,
    required this.percent,
  });

  final TopSymbolStat symbol;
  final Color color;
  final double percent;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32.w,
            child: Text(
              _formatLot(symbol.totalLot),
              style: TextStyle(
                color: AppColors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (percent / 100).clamp(0.0, 1.0),
                  minHeight: 7.h,
                  backgroundColor: AppColors.white.withValues(alpha: 0.08),
                  color: color,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          SizedBox(
            width: 64.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  symbol.symbol,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${percent.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.45),
                    fontSize: 9.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
