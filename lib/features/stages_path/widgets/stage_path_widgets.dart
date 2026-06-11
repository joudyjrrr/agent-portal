import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/tiers/agent_tier_service.dart';
import '../models/stage_path_models.dart';
import '../models/stage_path_rewards.dart';
import 'stage_path_floating_rewards.dart';
import 'stage_path_theme.dart';
import 'stage_path_tier_detail_dialog.dart';

const Color _lockedSilver = Color(0xFF94A3B8);
const Color _lockedSilverDark = Color(0xFF64748B);

class StagePathExclusiveBanner extends StatelessWidget {
  const StagePathExclusiveBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.18),
            AppColors.navyDark,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.workspace_premium_rounded,
              color: AppColors.gold, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.exclusiveWorldTitle,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.exclusiveWorldSubtitle,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.65),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.workspace_premium_rounded,
              color: AppColors.gold, size: 18),
        ],
      ),
    );
  }
}

class StagePathTimelineItem extends StatelessWidget {
  const StagePathTimelineItem({
    super.key,
    required this.item,
    this.nodeKey,
    this.cardKey,
  });

  final StagePathTierItem item;
  final GlobalKey? nodeKey;
  final GlobalKey? cardKey;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: cardKey,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 42,
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        color: AppColors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    KeyedSubtree(
                      key: nodeKey,
                      child: _TimelineNode(item: item),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: StagePathTierCard(item: item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({required this.item});

  final StagePathTierItem item;

  @override
  Widget build(BuildContext context) {
    return switch (item.state) {
      StagePathTierState.completed => _CircleNode(
          borderColor: const Color(0xFF38BDF8),
          glow: true,
          child: const Icon(
            Icons.check_rounded,
            color: Color(0xFF38BDF8),
            size: 18,
          ),
        ),
      StagePathTierState.current => _CircleNode(
          borderColor: AppColors.gold,
          glow: true,
          fill: AppColors.gold.withValues(alpha: 0.15),
          child: Text(
            '${item.tierRankId}',
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      StagePathTierState.next => _CircleNode(
          borderColor: AppColors.gold,
          child: Text(
            '${item.tierRankId}',
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      StagePathTierState.upcoming => _CircleNode(
          borderColor: AppColors.gold,
          child: Text(
            '${item.tierRankId}',
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      StagePathTierState.locked => _CircleNode(
          borderColor: _lockedSilver.withValues(alpha: 0.45),
          fill: _lockedSilver.withValues(alpha: 0.1),
          child: Icon(
            Icons.lock_outline_rounded,
            color: _lockedSilver.withValues(alpha: 0.85),
            size: 16,
          ),
        ),
    };
  }
}

class _CircleNode extends StatelessWidget {
  const _CircleNode({
    required this.borderColor,
    required this.child,
    this.glow = false,
    this.fill,
  });

  final Color borderColor;
  final Widget child;
  final bool glow;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill ?? AppColors.navyDark,
        border: Border.all(color: borderColor, width: 1.6),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: borderColor.withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class StagePathTierCard extends StatelessWidget {
  const StagePathTierCard({super.key, required this.item});

  final StagePathTierItem item;

  @override
  Widget build(BuildContext context) {
    final isLocked = item.state == StagePathTierState.locked;
    final rewards = StagePathRewardsCatalog.forTierId(item.tierId);
    final titleColor = isLocked
        ? _lockedSilver
        : (item.isExclusive ? AppColors.gold : const Color(0xFF38BDF8));
    final mutedTextColor = isLocked
        ? _lockedSilverDark
        : AppColors.white.withValues(alpha: 0.5);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: stagePathCardDecoration(
        border: Border.all(
          color: switch (item.state) {
            StagePathTierState.current =>
              AppColors.gold.withValues(alpha: 0.45),
            StagePathTierState.locked =>
              _lockedSilver.withValues(alpha: 0.22),
            _ => AppColors.white.withValues(alpha: 0.08),
          },
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.programLabel,
                        style: TextStyle(
                          color: mutedTextColor,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        item.tierName,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isLocked) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 12,
                              color: _lockedSilverDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppStrings.stageLockedBadge,
                              style: TextStyle(
                                color: _lockedSilverDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (rewards.hasRewards) ...[
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: rewards.headerSlotWidth,
                        ),
                        child: ClipRect(
                          child: StagePathFloatingRewards(
                            rewards: rewards,
                            locked: isLocked,
                            isExclusive: item.isExclusive,
                            headerSlot: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                _InfoButton(
                  onTap: isLocked
                      ? null
                      : () => showStagePathTierDetailDialog(context, item),
                ),
              ],
            ),
            if (item.requirementsPreview != null) ...[
              const SizedBox(height: 12),
              Text(
                item.requirementsPreview!,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: isLocked
                      ? _lockedSilver.withValues(alpha: 0.75)
                      : AppColors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
            if (item.progressItems.isNotEmpty) ...[
              const SizedBox(height: 14),
              for (var i = 0; i < item.progressItems.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _ProgressRow(item: item.progressItems[i]),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoButton extends StatelessWidget {
  const _InfoButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.navyDark,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: enabled
                  ? AppColors.white.withValues(alpha: 0.12)
                  : _lockedSilver.withValues(alpha: 0.18),
            ),
          ),
          child: Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: enabled
                ? AppColors.white.withValues(alpha: 0.7)
                : _lockedSilver.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.item});

  final StagePathProgressItem item;

  @override
  Widget build(BuildContext context) {
    final formatter = AgentTierService.instance;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                item.icon == StagePathProgressIcon.clients
                    ? Icons.groups_rounded
                    : Icons.local_fire_department_rounded,
                color: const Color(0xFF38BDF8),
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '${formatter.formatCount(item.current)} / ${formatter.formatCount(item.target)}',
                style: const TextStyle(color: AppColors.white, fontSize: 12),
              ),
              const SizedBox(width: 8),
              Text(
                item.percentText,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.55),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 5,
              backgroundColor: AppColors.white.withValues(alpha: 0.12),
              color: const Color(0xFF38BDF8),
            ),
          ),
        ],
      ),
    );
  }
}
