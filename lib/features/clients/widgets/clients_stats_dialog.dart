import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/client_stats_repository.dart';
import '../models/client_stats.dart';

const Color _dialogBg = Color(0xFF0B0E1E);
const Color _cardBg = Color(0xFF12162B);
const Color _cyan = Color(0xFF22D3EE);
const Color _purple = Color(0xFF9333EA);
const Color _orange = Color(0xFFF97316);
const Color _barTrack = Color(0xFF1E293B);
const double _minDonutRing = 0.6;
Future<void> showClientsStatsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => const ClientsStatsDialog(),
  );
}

class ClientsStatsDialog extends StatefulWidget {
  const ClientsStatsDialog({super.key});

  @override
  State<ClientsStatsDialog> createState() => _ClientsStatsDialogState();
}

class _ClientsStatsDialogState extends State<ClientsStatsDialog> {
  final _repository = ClientStatsRepository();
  ClientStats? _stats;
  bool _loading = true;
  String? _error;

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
      final stats = await _repository.fetchMyClientsStats();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } on ClientStatsException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadClientStatsError;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Dialog(
          backgroundColor: _dialogBg,
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 0.92.sh),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: AppColors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const Spacer(),
                      Text(
                        AppStrings.statistics,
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
                          border: Border.all(
                            color: _cyan.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          Icons.pie_chart_outline_rounded,
                          color: _cyan,
                          size: 18.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(child: _buildBody()),
              ],
            ),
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

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _VerificationCard(stats: stats.verification),
          SizedBox(height: 12.h),
          _CombinedSegmentsCard(
            sections: [
              _SegmentSectionData(
                title: AppStrings.referralsVsTransfers,
                leftLabel: AppStrings.referrals,
                leftValue: stats.referralTransfer.referrals,
                leftColor: _purple,
                rightLabel: AppStrings.transfers,
                rightValue: stats.referralTransfer.transfers,
                rightColor: _cyan,
              ),
              _SegmentSectionData(
                title: AppStrings.depositorsByBalance,
                leftLabel: AppStrings.fundedWithoutBalance,
                leftValue: stats.funding.fundedWithoutBalance,
                leftColor: _purple,
                rightLabel: AppStrings.fundedWithBalance,
                rightValue: stats.funding.fundedWithBalance,
                rightColor: _cyan,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _AccountStatusDonutCard(accounts: stats.accounts),
          if (stats.countries.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _CountriesDonutCard(countries: stats.countries),
          ],
        ],
      ),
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
      padding: EdgeInsets.all(14.w),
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
            style: TextStyle(
              color: AppColors.white,
              fontSize: 13.sp,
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

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.stats});

  final VerificationStats stats;

  @override
  Widget build(BuildContext context) {
    final total = stats.total;

    return _StatsCard(
      title: AppStrings.accountDistribution,
      child: Column(
        children: [
          _VerificationRow(
            label: AppStrings.verifiedWithBonus,
            count: stats.verifiedWithBonus,
            total: total,
            color: _cyan,
          ),
          SizedBox(height: 10.h),
          _VerificationRow(
            label: AppStrings.verifiedWithoutBonus,
            count: stats.verifiedWithoutBonus,
            total: total,
            color: _cyan,
          ),
          SizedBox(height: 10.h),
          _VerificationRow(
            label: AppStrings.unverifiedBadge,
            count: stats.notVerified,
            total: total,
            color: _orange,
          ),
          SizedBox(height: 12.h),
          Divider(color: AppColors.white.withValues(alpha: 0.08), height: 1),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.total,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.55),
                  fontSize: 12.sp,
                ),
              ),
              Text(
                '$total',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerificationRow extends StatelessWidget {
  const _VerificationRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = percentValue(count, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.75),
                fontSize: 12.sp,
              ),
            ),
            Text(
              '$count (${formatPercent(count, total)})',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6.h,
            backgroundColor: _barTrack,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _SegmentSectionData {
  const _SegmentSectionData({
    required this.title,
    required this.leftLabel,
    required this.leftValue,
    required this.leftColor,
    required this.rightLabel,
    required this.rightValue,
    required this.rightColor,
  });

  final String title;
  final String leftLabel;
  final int leftValue;
  final Color leftColor;
  final String rightLabel;
  final int rightValue;
  final Color rightColor;
}

class _CombinedSegmentsCard extends StatelessWidget {
  const _CombinedSegmentsCard({required this.sections});

  final List<_SegmentSectionData> sections;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) ...[
              SizedBox(height: 14.h),
              Divider(
                color: AppColors.white.withValues(alpha: 0.08),
                height: 1,
              ),
              SizedBox(height: 14.h),
            ],
            _SegmentSection(data: sections[i]),
          ],
        ],
      ),
    );
  }
}

class _SegmentSection extends StatelessWidget {
  const _SegmentSection({required this.data});

  final _SegmentSectionData data;

  @override
  Widget build(BuildContext context) {
    final total = data.leftValue + data.rightValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          data.title,
          style: TextStyle(
            color: AppColors.white,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _LegendItem(
                color: data.leftColor,
                label: data.leftLabel,
                value: data.leftValue,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _LegendItem(
                color: data.rightColor,
                label: data.rightLabel,
                value: data.rightValue,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _SegmentedBar(
          leftValue: data.leftValue,
          rightValue: data.rightValue,
          leftColor: data.leftColor,
          rightColor: data.rightColor,
          total: total,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Flexible(
          fit: FlexFit.loose,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.7),
              fontSize: 11.sp,
            ),
            overflow: TextOverflow.visible,
            softWrap: false,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          '$value',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SegmentedBar extends StatelessWidget {
  const _SegmentedBar({
    required this.leftValue,
    required this.rightValue,
    required this.leftColor,
    required this.rightColor,
    required this.total,
  });

  final int leftValue;
  final int rightValue;
  final Color leftColor;
  final Color rightColor;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (total == 0) {
      return Container(
        height: 28.h,
        decoration: BoxDecoration(
          color: _barTrack,
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: Text(
          '0.0%',
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.5),
            fontSize: 11.sp,
          ),
        ),
      );
    }

    final leftFraction = leftValue / total;
    final rightFraction = rightValue / total;

    return SizedBox(
      height: 28.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final leftWidth = width * leftFraction;
          final rightWidth = width * rightFraction;
          final showLeftLabel = leftWidth > 48;
          final showRightLabel = rightWidth > 48;

          return Row(
            children: [
              if (leftValue > 0)
                Container(
                  width: leftWidth,
                  decoration: BoxDecoration(
                    color: leftColor,
                    borderRadius: BorderRadiusDirectional.horizontal(
                      start: Radius.circular(14.r),
                      end: rightValue == 0 ? Radius.circular(14.r) : Radius.zero,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: showLeftLabel
                      ? Text(
                          formatPercent(leftValue, total),
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
              if (rightValue > 0)
                Container(
                  width: rightWidth,
                  decoration: BoxDecoration(
                    color: rightColor,
                    borderRadius: BorderRadiusDirectional.horizontal(
                      start: leftValue == 0 ? Radius.circular(14.r) : Radius.zero,
                      end: Radius.circular(14.r),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: showRightLabel
                      ? Text(
                          formatPercent(rightValue, total),
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountStatusDonutCard extends StatelessWidget {
  const _AccountStatusDonutCard({required this.accounts});

  final AccountsStats accounts;

  static const double _chartSize = 70;

  @override
  Widget build(BuildContext context) {
    final active = accounts.activeAccounts;
    final inactive = accounts.inactiveAccounts;
    final total = accounts.total;
    final activePct = formatPercent(active, total);
    final inactivePct = formatPercent(inactive, total);

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 18.h),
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
              Text(
                AppStrings.accountStatus,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              _StatusBadge(
                color: _cyan,
                label: '$activePct ${AppStrings.active}',
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: (_chartSize + 8).r,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (active > 0)
                  Padding(
                    padding: EdgeInsets.only(top: 20.r),
                    child: _ChartCallout(
                      value: '$active',
                      color: _cyan,
                      lineAtEnd: false,
                    ),
                  ),
                Expanded(
                  child: _DonutChart(
                    size: _chartSize,
                    ringThickness: _minDonutRing,
                    sections: [
                      _DonutSection(value: inactive, color: _purple),
                      _DonutSection(value: active, color: _cyan),
                    ],
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$total',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          AppStrings.accountSingular,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.5),
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (inactive > 0)
                  Padding(
                    padding: EdgeInsets.only(bottom: 18.r),
                    child: _ChartCallout(
                      value: '$inactive',
                      color: _purple,
                      lineAtEnd: true,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendDot(
                color: _cyan,
                label: '$activePct ${AppStrings.active}',
              ),
              _LegendDot(
                color: _purple,
                label: '$inactivePct ${AppStrings.archivedAccounts}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.navyDark,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.w,
            height: 7.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCallout extends StatelessWidget {
  const _ChartCallout({
    required this.value,
    required this.color,
    required this.lineAtEnd,
  });

  final String value;
  final Color color;
  final bool lineAtEnd;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 6.w,
      height: 6.w,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    final text = Text(
      value,
      style: TextStyle(
        color: AppColors.white,
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.navyDark,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: lineAtEnd
            ? [text, SizedBox(width: 5.w), dot]
            : [dot, SizedBox(width: 5.w), text],
      ),
    );
  }
}

class _CountriesDonutCard extends StatelessWidget {
  const _CountriesDonutCard({required this.countries});

  final List<CountryStat> countries;

  static const _colors = [_purple, _cyan, _orange];

  @override
  Widget build(BuildContext context) {
    final total = countries.fold<int>(0, (sum, c) => sum + c.total);
    final top = countries.reduce(
      (a, b) => a.total >= b.total ? a : b,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 32.h),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.clientsByCountry,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          for (var i = 0; i < countries.length; i++) ...[
            if (i > 0) SizedBox(height: 14.h),
            _CountryProgressRow(
              country: countries[i].country,
              count: countries[i].total,
              total: total,
              color: _colors[i % _colors.length],
            ),
          ],
          SizedBox(height: 24.h),
          _DonutChartArea(
            chartSize: 58,
            ringThickness: _minDonutRing,
            extraHeight: 28,
            sections: [
              for (var i = 0; i < countries.length; i++)
                _DonutSection(
                  value: countries[i].total,
                  color: _colors[i % _colors.length],
                ),
            ],
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.highest,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.55),
                    fontSize: 8.sp,
                  ),
                ),
                Text(
                  top.country,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${top.total}',
                  style: TextStyle(
                    color: _cyan,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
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

class _CountryProgressRow extends StatelessWidget {
  const _CountryProgressRow({
    required this.country,
    required this.count,
    required this.total,
    required this.color,
  });

  final String country;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = percentValue(count, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  country,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.8),
                    fontSize: 12.sp,
                  ),
                ),
                Text(
                  formatPercent(count, total),
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.5),
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
            Text(
              '$count',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6.h,
            backgroundColor: _barTrack,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _DonutSection {
  const _DonutSection({required this.value, required this.color});

  final int value;
  final Color color;
}

class _DonutChartArea extends StatelessWidget {
  const _DonutChartArea({
    required this.chartSize,
    required this.ringThickness,
    required this.sections,
    required this.center,
    this.extraHeight = 0,
  });

  final double chartSize;
  final double ringThickness;
  final List<_DonutSection> sections;
  final Widget center;
  final double extraHeight;

  @override
  Widget build(BuildContext context) {
    final chartDiameter = chartSize.r;
    final areaHeight = chartDiameter + extraHeight.r;

    return SizedBox(
      height: areaHeight,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _DonutChart(
            size: chartSize,
            ringThickness: ringThickness,
            sections: sections,
            center: center,
          ),
        ],
      ),
    );
  }
}

class _DonutChart extends StatelessWidget {
  const _DonutChart({
    required this.sections,
    required this.center,
    this.size = 70,
    this.ringThickness = _minDonutRing,
  });

  final List<_DonutSection> sections;
  final Widget center;
  final double size;
  final double ringThickness;

  @override
  Widget build(BuildContext context) {
    final total = sections.fold<int>(0, (sum, s) => sum + s.value);
    final visible = sections.where((s) => s.value > 0).toList();
    final chartSize = size.r;
    final ring = ringThickness.r.clamp(0.5.r, chartSize / 2 - 2.r);
    final outerRadius = (chartSize / 2) - 1.5.r;
    final innerRadius = outerRadius - ring;

    if (total == 0 || visible.isEmpty) {
      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: chartSize,
            height: chartSize,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.08),
                  width: ring,
                ),
              ),
            ),
          ),
          center,
        ],
      );
    }

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: chartSize,
          height: chartSize,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: innerRadius,
              startDegreeOffset: -90,
              borderData: FlBorderData(show: false),
              sections: [
                for (final section in visible)
                  PieChartSectionData(
                    value: section.value.toDouble(),
                    color: section.color,
                    radius: outerRadius,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        center,
      ],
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
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.7),
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}
