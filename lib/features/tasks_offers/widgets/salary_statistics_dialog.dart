import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/salary_statistics_repository.dart';
import '../models/salary_statistics.dart';

const Color _dialogBg = Color(0xFF0B0E1E);
const Color _cardBg = Color(0xFF12162B);
const Color _chartBg = Color(0xFF0A1628);
const Color _cyan = Color(0xFF22D3EE);
const Color _purple = Color(0xFF9333EA);
const Color _mutedText = Color(0xFFB0B8C8);

Future<void> showSalaryStatisticsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => const SalaryStatisticsDialog(),
  );
}

class SalaryStatisticsDialog extends StatefulWidget {
  const SalaryStatisticsDialog({
    super.key,
    this.embedded = false,
    this.onClose,
  });

  final bool embedded;
  final VoidCallback? onClose;

  @override
  State<SalaryStatisticsDialog> createState() => _SalaryStatisticsDialogState();
}

class _SalaryStatisticsDialogState extends State<SalaryStatisticsDialog> {
  final _repository = SalaryStatisticsRepository();
  SalaryStatistics? _stats;
  bool _loading = true;
  String? _error;

  void _closeDialog() {
    if (widget.onClose != null) {
      widget.onClose!();
      return;
    }
    Navigator.pop(context);
  }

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
      final stats = await _repository.fetch();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } on SalaryStatisticsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadSalaryStatsError;
        _loading = false;
      });
    }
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
                    IconButton(
                      onPressed: _closeDialog,
                      icon: const Icon(Icons.close, color: AppColors.white),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const Spacer(),
                    Text(
                      AppStrings.salaryStatistics,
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
                        color: _purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: _purple.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Icon(
                        Icons.pie_chart_outline_rounded,
                        color: _purple,
                        size: 18.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(child: _buildBody()),
            ],
          ),
        );

        return Directionality(
          textDirection: LocaleController.instance.textDirection,
          child: widget.embedded
              ? Material(
                  color: _dialogBg,
                  borderRadius: BorderRadius.circular(20.r),
                  clipBehavior: Clip.antiAlias,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: content,
                  ),
                )
              : Dialog(
                  backgroundColor: _dialogBg,
                  insetPadding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                    side: BorderSide(
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: content,
                ),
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

    if (_error != null) {
      return Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.6),
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: _load,
              child: Text(
                AppStrings.retry,
                style: TextStyle(color: _cyan, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      );
    }

    final stats = _stats!;
    final latest = stats.latest;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PointsLotCard(entries: stats.entries, latest: latest),
          SizedBox(height: 12.h),
          _PaidSalaryCard(
            entries: stats.entries,
            latest: latest,
            hasData: stats.hasPaidSalaryData,
          ),
        ],
      ),
    );
  }
}

class _PointsLotCard extends StatelessWidget {
  const _PointsLotCard({
    required this.entries,
    required this.latest,
  });

  final List<SalaryStatisticsEntry> entries;
  final SalaryStatisticsEntry? latest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.pointsAndLot,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 6.h,
            children: [
              _LegendDot(label: AppStrings.totalPoints, color: _purple),
              _LegendDot(
                label: AppStrings.totalDepositedAccountsLot,
                color: _cyan,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              _ValueBadge(
                value: _formatValue(latest?.totalPoints ?? 0),
                color: _purple,
              ),
              SizedBox(width: 8.w),
              _ValueBadge(
                value: '${_formatValue(latest?.totalLot ?? 0)} ${AppStrings.lot}',
                color: _cyan,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _GroupedPointsLotChart(entries: entries),
        ],
      ),
    );
  }
}

class _PaidSalaryCard extends StatelessWidget {
  const _PaidSalaryCard({
    required this.entries,
    required this.latest,
    required this.hasData,
  });

  final List<SalaryStatisticsEntry> entries;
  final SalaryStatisticsEntry? latest;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.paidSalary,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    _LegendDot(label: AppStrings.paidSalary, color: _cyan),
                  ],
                ),
              ),
              _ValueBadge(
                value: 'USD ${_formatValue(latest?.paidSalary ?? 0)}',
                color: _cyan,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (hasData)
            _PaidSalaryChart(entries: entries)
          else
            Container(
              height: 120.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _chartBg,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Text(
                AppStrings.noSalaryStatsToShow,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _mutedText,
                  fontSize: 12.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupedPointsLotChart extends StatelessWidget {
  const _GroupedPointsLotChart({required this.entries});

  final List<SalaryStatisticsEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return SizedBox(
        height: 170.h,
        child: Center(
          child: Text(
            AppStrings.noSalaryStatsToShow,
            style: TextStyle(color: _mutedText, fontSize: 12.sp),
          ),
        ),
      );
    }

    final maxValue = entries.fold<double>(0, (max, entry) {
      return math.max(max, math.max(entry.totalPoints, entry.totalLot));
    });
    final maxY = _niceMaxY(maxValue);
    final interval = _niceInterval(maxY);
    final chartWidth = math.max(entries.length * 42.0, 220.w);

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
                      if (index < 0 || index >= entries.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          entries[index].chartLabel,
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
                for (var i = 0; i < entries.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: entries[i].totalPoints,
                        width: 8.w,
                        color: _purple,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3.r),
                        ),
                      ),
                      BarChartRodData(
                        toY: entries[i].totalLot,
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

class _PaidSalaryChart extends StatelessWidget {
  const _PaidSalaryChart({required this.entries});

  final List<SalaryStatisticsEntry> entries;

  @override
  Widget build(BuildContext context) {
    final maxValue =
        entries.fold<double>(0, (max, entry) => math.max(max, entry.paidSalary));
    final maxY = _niceMaxY(maxValue);
    final interval = _niceInterval(maxY);
    final chartWidth = math.max(entries.length * 36.0, 220.w);

    return Container(
      height: 150.h,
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
                      if (index < 0 || index >= entries.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          entries[index].chartLabel,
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
                for (var i = 0; i < entries.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: entries[i].paidSalary,
                        width: 12.w,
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            color: _mutedText,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}

class _ValueBadge extends StatelessWidget {
  const _ValueBadge({required this.value, required this.color});

  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

String _formatValue(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

double _niceMaxY(double maxValue) {
  if (maxValue <= 0) return 75;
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
  return maxY / 4;
}
