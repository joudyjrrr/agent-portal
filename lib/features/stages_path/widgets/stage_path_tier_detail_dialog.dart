import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/stage_path_models.dart';
import '../models/stage_path_rewards.dart';
import 'stage_path_floating_rewards.dart';
import 'stage_path_theme.dart';

Future<void> showStagePathTierDetailDialog(
  BuildContext context,
  StagePathTierItem item,
) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (context) => StagePathTierDetailDialog(item: item),
  );
}

class StagePathTierDetailDialog extends StatelessWidget {
  const StagePathTierDetailDialog({super.key, required this.item});

  final StagePathTierItem item;

  @override
  Widget build(BuildContext context) {
    final isCompleted = item.state == StagePathTierState.completed;
    final isLocked = item.state == StagePathTierState.locked;
    final groupedSections = _groupSections(item.sections);
    final rewards = StagePathRewardsCatalog.forTierId(item.tierId);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        decoration: stagePathCardDecoration().copyWith(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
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
                              color: AppColors.white.withValues(alpha: 0.55),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            item.tierName,
                            style: TextStyle(
                              color: item.isExclusive
                                  ? AppColors.gold
                                  : const Color(0xFF38BDF8),
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isCompleted) ...[
                      Container(
                        margin: const EdgeInsetsDirectional.only(end: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentGreen.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.accentGreen.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          AppStrings.stageCompletedBadge,
                          style: const TextStyle(
                            color: AppColors.accentGreen,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ),
                if (rewards.hasRewards) ...[
                  const SizedBox(height: 14),
                  StagePathFloatingRewards(
                    rewards: rewards,
                    locked: isLocked,
                    isExclusive: item.isExclusive,
                    compact: true,
                  ),
                ],
                const SizedBox(height: 14),
                for (var i = 0; i < groupedSections.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Text(
                    groupedSections[i].title,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.55),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SectionBox(text: groupedSections[i].description),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

List<StagePathSection> _groupSections(List<StagePathSection> sections) {
  StagePathSection? requirements;
  final benefitsParts = <String>[];

  for (final section in sections) {
    final kind = _sectionKind(section.title);
    if (kind == _SectionKind.requirements) {
      requirements = section;
    } else if (kind == _SectionKind.benefits || kind == _SectionKind.rewards) {
      if (section.description.trim().isNotEmpty) {
        benefitsParts.add(section.description.trim());
      }
    }
  }

  final grouped = <StagePathSection>[];
  if (requirements != null) grouped.add(requirements);

  if (benefitsParts.isNotEmpty) {
    grouped.add(
      StagePathSection(
        title: _benefitsTitle(sections),
        description: benefitsParts.join('\n'),
      ),
    );
  }

  return grouped;
}

enum _SectionKind { requirements, benefits, rewards, other }

_SectionKind _sectionKind(String title) {
  final normalized = title.trim().toLowerCase();
  if (normalized.contains('requirement') || normalized.contains('متطلب')) {
    return _SectionKind.requirements;
  }
  if (normalized.contains('reward') || normalized.contains('مكاف')) {
    return _SectionKind.rewards;
  }
  if (normalized.contains('benefit') || normalized.contains('مز')) {
    return _SectionKind.benefits;
  }
  return _SectionKind.other;
}

String _benefitsTitle(List<StagePathSection> sections) {
  for (final section in sections) {
    if (_sectionKind(section.title) == _SectionKind.benefits) {
      return section.title;
    }
  }
  return AppStrings.stageBenefits;
}

class _SectionBox extends StatelessWidget {
  const _SectionBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final lines = text
        .split('\n')
        .expand((line) => line.split(','))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lines.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == lines.length - 1 ? 0 : 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: const BoxDecoration(
                      color: AppColors.accentGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lines[i],
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        height: 1.45,
                      ),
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
