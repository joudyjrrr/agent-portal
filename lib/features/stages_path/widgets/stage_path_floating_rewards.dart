import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../models/stage_path_rewards.dart';

const Color _lockedSilver = Color(0xFF94A3B8);

class StagePathFloatingRewards extends StatefulWidget {
  const StagePathFloatingRewards({
    super.key,
    required this.rewards,
    required this.locked,
    required this.isExclusive,
    this.compact = false,
    this.headerSlot = false,
  });

  final StagePathTierRewards rewards;
  final bool locked;
  final bool isExclusive;
  final bool compact;
  final bool headerSlot;

  @override
  State<StagePathFloatingRewards> createState() =>
      _StagePathFloatingRewardsState();
}

class _StagePathFloatingRewardsState extends State<StagePathFloatingRewards>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _accent {
    if (widget.locked) return _lockedSilver;
    return widget.isExclusive ? AppColors.gold : const Color(0xFF38BDF8);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.rewards.items;
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.compact && !widget.headerSlot) ...[
          Text(
            AppStrings.stageRewards,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.5),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            if (items.length >= 3) {
              return _OrbitRewards(
                items: items,
                t: _controller.value,
                accent: _accent,
                locked: widget.locked,
                compact: widget.compact || widget.headerSlot,
                headerSlot: widget.headerSlot,
              );
            }
            return _InlineRewards(
              items: items,
              t: _controller.value,
              accent: _accent,
              locked: widget.locked,
              headerSlot: widget.headerSlot,
            );
          },
        ),
      ],
    );
  }
}

class _OrbitRewards extends StatelessWidget {
  const _OrbitRewards({
    required this.items,
    required this.t,
    required this.accent,
    required this.locked,
    required this.compact,
    this.headerSlot = false,
  });

  final List<StagePathRewardItem> items;
  final double t;
  final Color accent;
  final bool locked;
  final bool compact;
  final bool headerSlot;

  @override
  Widget build(BuildContext context) {
    final height = headerSlot ? 82.0 : (compact ? 96.0 : 118.0);

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final center = Offset(
            width / 2,
            headerSlot ? height - 12 : height - 18,
          );
          final baseRadius = math.min(
            width * (headerSlot ? 0.38 : 0.34),
            headerSlot ? 40.0 : 52.0,
          );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _RewardArcPainter(
                  center: center,
                  radius: baseRadius,
                  accent: accent,
                  locked: locked,
                ),
              ),
              for (var i = 0; i < items.length; i++)
                _buildOrb(
                  item: items[i],
                  index: i,
                  count: items.length,
                  center: center,
                  baseRadius: baseRadius,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrb({
    required StagePathRewardItem item,
    required int index,
    required int count,
    required Offset center,
    required double baseRadius,
  }) {
    final angle = _orbitAngle(index, count);
    final bob = math.sin((t * math.pi * 2) + (index * 0.9)) * 6;
    final drift = math.cos((t * math.pi * 2) + (index * 0.55)) * 3;
    final radius = baseRadius + bob;
    final halfSize = item.isCash ? (headerSlot ? 36.0 : 44.0) : 22.0;
    final x = center.dx + radius * math.cos(angle) + drift - halfSize;
    final y = center.dy + radius * math.sin(angle) - halfSize;

    return Positioned(
      left: x,
      top: y,
      child: _RewardOrb(
        item: item,
        accent: accent,
        locked: locked,
        showLabel: !compact && !headerSlot,
        small: headerSlot,
        headerSlot: headerSlot,
      ),
    );
  }

  double _orbitAngle(int index, int count) {
    const start = -2.72;
    const end = -0.42;
    if (count == 1) return (start + end) / 2;
    return start + (end - start) * index / (count - 1);
  }
}

class _InlineRewards extends StatelessWidget {
  const _InlineRewards({
    required this.items,
    required this.t,
    required this.accent,
    required this.locked,
    this.headerSlot = false,
  });

  final List<StagePathRewardItem> items;
  final double t;
  final Color accent;
  final bool locked;
  final bool headerSlot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: headerSlot
          ? (items.any((item) => item.isCash) ? 62 : 58)
          : 74,
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(width: headerSlot ? 4 : 12),
              Transform.translate(
                offset: Offset(
                  0,
                  math.sin((t * math.pi * 2) + (i * 1.1)) *
                      (headerSlot ? 3 : 5),
                ),
                child: _RewardOrb(
                  item: items[i],
                  accent: accent,
                  locked: locked,
                  showLabel: !headerSlot,
                  large: items.length == 1 && !headerSlot,
                  small: headerSlot,
                  headerSlot: headerSlot,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RewardOrb extends StatelessWidget {
  const _RewardOrb({
    required this.item,
    required this.accent,
    required this.locked,
    required this.showLabel,
    this.large = false,
    this.small = false,
    this.headerSlot = false,
  });

  final StagePathRewardItem item;
  final Color accent;
  final bool locked;
  final bool showLabel;
  final bool large;
  final bool small;
  final bool headerSlot;

  @override
  Widget build(BuildContext context) {
    if (item.isCash) {
      return _CashRewardChip(
        item: item,
        accent: accent,
        locked: locked,
        headerSlot: headerSlot,
        showSubtitle: showLabel,
      );
    }

    final size = small ? 34.0 : (large ? 54.0 : 44.0);
    final emojiSize = small ? 16.0 : (large ? 24.0 : 20.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: locked ? 0.12 : 0.24),
                AppColors.navyDark,
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: locked ? 0.28 : 0.42),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: locked ? 0.08 : 0.18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            item.emoji,
            style: TextStyle(fontSize: emojiSize),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 4),
          SizedBox(
            width: size + 16,
            child: Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: locked ? 0.45 : 0.72),
                fontSize: 9,
                height: 1.15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CashRewardChip extends StatelessWidget {
  const _CashRewardChip({
    required this.item,
    required this.accent,
    required this.locked,
    required this.headerSlot,
    required this.showSubtitle,
  });

  final StagePathRewardItem item;
  final Color accent;
  final bool locked;
  final bool headerSlot;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final cashLabel = LocaleController.instance.isArabic ? 'كاش' : 'Cash';
    final amountSize = headerSlot ? 11.0 : 13.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: headerSlot ? 6 : 10,
        vertical: headerSlot ? 5 : 8,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: locked ? 0.1 : 0.22),
            AppColors.navyDark,
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: locked ? 0.25 : 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: locked ? 0.06 : 0.16),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.emoji,
                style: TextStyle(fontSize: headerSlot ? 12 : 14),
              ),
              const SizedBox(width: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.formattedCash,
                  style: TextStyle(
                    color: locked
                        ? AppColors.white.withValues(alpha: 0.55)
                        : accent,
                    fontSize: amountSize,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          if (showSubtitle) ...[
            const SizedBox(height: 3),
            Text(
              cashLabel,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: locked ? 0.35 : 0.55),
                fontSize: headerSlot ? 8 : 9,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RewardArcPainter extends CustomPainter {
  const _RewardArcPainter({
    required this.center,
    required this.radius,
    required this.accent,
    required this.locked,
  });

  final Offset center;
  final double radius;
  final Color accent;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = -2.72;
    const sweep = (-0.42) - startAngle;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = accent.withValues(alpha: locked ? 0.35 : 0.55);
    canvas.drawArc(rect, startAngle, sweep, false, paint);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..color = accent.withValues(alpha: locked ? 0.06 : 0.14);
    canvas.drawArc(rect, startAngle, sweep, false, glow);
  }

  @override
  bool shouldRepaint(covariant _RewardArcPainter oldDelegate) {
    return oldDelegate.center != center ||
        oldDelegate.radius != radius ||
        oldDelegate.accent != accent ||
        oldDelegate.locked != locked;
  }
}
