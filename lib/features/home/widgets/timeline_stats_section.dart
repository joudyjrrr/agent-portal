import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/utils/date_labels.dart';
import '../data/timeline_stats_repository.dart';
import '../models/timeline_stats.dart';
import 'date_range_picker_dialog.dart';

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);
const Color _chartBg = Color(0xFF0A1628);

class TimelineStatsSection extends StatefulWidget {
  const TimelineStatsSection({super.key});

  @override
  State<TimelineStatsSection> createState() => _TimelineStatsSectionState();
}

class _TimelineStatsSectionState extends State<TimelineStatsSection> {
  final _repository = TimelineStatsRepository();
  late DateTime _from;
  late DateTime _to;
  TimelineStats? _stats;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _from = DateTime(now.year, 1, 1);
    _to = DateTime(now.year, now.month, now.day);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final stats = await _repository.fetch(from: _from, to: _to);
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } on TimelineStatsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadTimelineStatsError;
        _loading = false;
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

  String get _rangeLabel =>
      '${DateLabels.rangeLabel(_from)} – ${DateLabels.rangeLabel(_to)}';

  String _formatNet(int value) {
    if (value > 0) return '+$value';
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final content = _loading
            ? const _ChartLoader()
            : _error != null
                ? _ChartError(message: _error!)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InOutContent(
                        stats: _stats!,
                        formatNet: _formatNet,
                      ),
                      const SizedBox(height: 10),
                      _Source0Content(stats: _stats!),
                    ],
                  );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            _SectionCard(
              title: AppStrings.entryExitStatsTitle,
              rangeLabel: _rangeLabel,
              onPickDate: _pickDateRange,
              child: content,
            ),
          ],
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.rangeLabel,
    required this.onPickDate,
    required this.child,
  });

  final String title;
  final String rangeLabel;
  final VoidCallback onPickDate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: appCardDecoration(
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                flex: 0,
                child: _DateRangeButton(
                  label: rangeLabel,
                  onTap: onPickDate,
                ),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DateRangeButton extends StatelessWidget {
  const _DateRangeButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: AppColors.white.withValues(alpha: 0.7),
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InOutContent extends StatelessWidget {
  const _InOutContent({
    required this.stats,
    required this.formatNet,
  });

  final TimelineStats stats;
  final String Function(int) formatNet;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryGradientCard(
          label: AppStrings.totalIn,
          value: '${stats.inTotal}',
          icon: Icons.arrow_upward_rounded,
          accentColor: const Color(0xFF34D399),
        ),
        const SizedBox(height: 8),
        _SummaryGradientCard(
          label: AppStrings.totalOut,
          value: '${stats.outTotal}',
          icon: Icons.arrow_downward_rounded,
          accentColor: const Color(0xFFF87171),
        ),
        const SizedBox(height: 8),
        _SummaryGradientCard(
          label: AppStrings.net,
          value: formatNet(stats.netTotal),
          icon: Icons.arrow_forward_rounded,
          accentColor: const Color(0xFF60A5FA),
          valueColor: const Color(0xFF5EEAD4),
        ),
        const SizedBox(height: 14),
        _InOutBarChart(days: stats.inOutDays),
      ],
    );
  }
}

class _Source0Content extends StatelessWidget {
  const _Source0Content({required this.stats});

  final TimelineStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.verifiedReferralAccountsTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        _SummaryGradientCard(
          label: AppStrings.totalVerifiedAccounts,
          value: '${stats.source0Total}',
          icon: Icons.verified_rounded,
          accentColor: const Color(0xFF34D399),
        ),
        const SizedBox(height: 14),
        _Source0LineChart(days: stats.source0Days),
      ],
    );
  }
}

class _SummaryGradientCard extends StatelessWidget {
  const _SummaryGradientCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.valueColor = AppColors.white,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: DecoratedBox(
        decoration: appCardDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        value,
                        style: TextStyle(
                          color: valueColor,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: accentColor.withValues(alpha: 0.9),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 3,
                color: accentColor.withValues(alpha: 0.85),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InOutBarChart extends StatelessWidget {
  const _InOutBarChart({required this.days});

  final List<TimelineDayInOut> days;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const _EmptyChart();

    final maxValue = days.fold<int>(
      0,
      (max, day) {
        final peak = day.inCount > day.outCount ? day.inCount : day.outCount;
        return peak > max ? peak : max;
      },
    );
    final maxY = (maxValue + 1).toDouble().clamp(2.0, double.infinity);
    final chartWidth = days.length * 14.0;

    return Container(
      height: 190,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      decoration: BoxDecoration(
        color: _chartBg,
        borderRadius: BorderRadius.circular(14),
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
                horizontalInterval: 1,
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
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= days.length) {
                        return const SizedBox.shrink();
                      }
                      final day = days[index];
                      final hasData = day.inCount > 0 || day.outCount > 0;
                      if (!hasData) return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          DateLabels.chartLabel(day.date),
                          style: TextStyle(
                            color: _mutedText,
                            fontSize: 9,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < days.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 2,
                    barRods: [
                      BarChartRodData(
                        toY: days[i].inCount.toDouble(),
                        width: 4,
                        color: AppColors.accentGreen,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(2),
                        ),
                      ),
                      BarChartRodData(
                        toY: days[i].outCount.toDouble(),
                        width: 4,
                        color: AppColors.accentRed,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(2),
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

class _Source0LineChart extends StatelessWidget {
  const _Source0LineChart({required this.days});

  final List<TimelineDayValue> days;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const _EmptyChart();

    final maxValue = days.fold<int>(
      0,
      (max, day) => day.value > max ? day.value : max,
    );
    final maxY = (maxValue + 1).toDouble().clamp(2.0, double.infinity);
    final chartWidth = days.length * 14.0;

    return Container(
      height: 190,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      decoration: BoxDecoration(
        color: _chartBg,
        borderRadius: BorderRadius.circular(14),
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
                horizontalInterval: 1,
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
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= days.length) {
                        return const SizedBox.shrink();
                      }
                      final day = days[index];
                      if (day.value <= 0) return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          DateLabels.chartLabel(day.date),
                          style: TextStyle(
                            color: _mutedText,
                            fontSize: 9,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < days.length; i++)
                      FlSpot(i.toDouble(), days[i].value.toDouble()),
                  ],
                  color: AppColors.accentGreen,
                  barWidth: 2,
                  isCurved: false,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) {
                      return FlDotCirclePainter(
                        radius: 3,
                        color: AppColors.accentGreen,
                        strokeWidth: 0,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(show: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartLoader extends StatelessWidget {
  const _ChartLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: CircularProgressIndicator(color: AppColors.teal),
      ),
    );
  }
}

class _ChartError extends StatelessWidget {
  const _ChartError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: _mutedText, fontSize: 13),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _chartBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '—',
        style: TextStyle(color: _mutedText, fontSize: 20),
      ),
    );
  }
}
