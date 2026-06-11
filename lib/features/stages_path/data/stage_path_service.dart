import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/tiers/agent_tier.dart';
import '../../../core/tiers/agent_tier_service.dart';
import '../../home/data/statistics_repository.dart';
import '../../home/models/trading_statistics.dart';
import '../models/stage_path_models.dart';
import 'stage_path_content_repository.dart';

class StagePathService {
  StagePathService({
    StagePathContentRepository? contentRepository,
    StatisticsRepository? statisticsRepository,
  })  : _contentRepository =
            contentRepository ?? StagePathContentRepository(),
        _statisticsRepository =
            statisticsRepository ?? StatisticsRepository();

  final StagePathContentRepository _contentRepository;
  final StatisticsRepository _statisticsRepository;

  Future<StagePathPageData> load() async {
    final authCheck = await AppSession.instance.ensureAuthCheck();
    final stats = await _statisticsRepository.fetchStatistics();
    final tierSections = await _contentRepository.fetchTierSections();
    await AgentTierService.instance.ensureLoaded();

    final tiers = _displayTiers();
    final currentRankId = authCheck.agentRankId;
    final upcomingRankIds = _upcomingRankIds(tiers, currentRankId, count: 2);

    final items = <StagePathTierItem>[];

    for (final tier in tiers) {
      final contentIndex = tier.agentRankId - 2;
      final sections = contentIndex >= 0 && contentIndex < tierSections.length
          ? tierSections[contentIndex]
          : const <StagePathSection>[];

      final state = _stateFor(
        tierRankId: tier.agentRankId,
        currentRankId: currentRankId,
        upcomingRankIds: upcomingRankIds,
      );

      final program = _programFor(tier.programId);
      final programLabel = LocaleController.instance.isArabic
          ? program?.labelAr ?? tier.programLabelAr
          : program?.labelEn ?? tier.programLabelAr;

      final tierName = LocaleController.instance.isArabic
          ? tier.nameAr
          : tier.nameEn;

      final requirementsPreview = _requirementsPreview(
        tier: tier,
        sections: sections,
        state: state,
      );

      final progressItems = state == StagePathTierState.next
          ? _buildProgressItems(tier, stats)
          : const <StagePathProgressItem>[];

      items.add(
        StagePathTierItem(
          tierId: tier.id,
          tierRankId: tier.agentRankId,
          tierName: tierName,
          programLabel: programLabel,
          isExclusive: tier.programId == 'exclusive',
          state: state,
          sections: sections,
          requirementsPreview: requirementsPreview,
          progressItems: progressItems,
          nextRankName: state == StagePathTierState.current
              ? _nextTierName(tiers, tier.agentRankId)
              : null,
          arrivalGiftAmount: _extractArrivalGift(sections),
          showExclusiveBannerBefore:
              tier.programId == 'exclusive' && tier.agentRankId == 6,
        ),
      );
    }

    return StagePathPageData(
      currentRankId: currentRankId,
      items: items,
    );
  }

  List<AgentTier> _displayTiers() {
    final programs = AgentTierService.instance.programs;
    final tiers = <AgentTier>[];

    for (final program in programs) {
      if (program.id != 'regular' && program.id != 'exclusive') continue;
      tiers.addAll(program.tiers);
    }

    tiers.sort((a, b) => a.agentRankId.compareTo(b.agentRankId));
    return tiers;
  }

  AgentTierProgram? _programFor(String programId) {
    for (final program in AgentTierService.instance.programs) {
      if (program.id == programId) return program;
    }
    return null;
  }

  List<int> _upcomingRankIds(
    List<AgentTier> tiers,
    int currentRankId, {
    int count = 2,
  }) {
    final ids = <int>[];
    for (final tier in tiers) {
      if (tier.agentRankId > currentRankId) {
        ids.add(tier.agentRankId);
        if (ids.length >= count) break;
      }
    }
    return ids;
  }

  String? _nextTierName(List<AgentTier> tiers, int currentRankId) {
    for (final tier in tiers) {
      if (tier.agentRankId > currentRankId) {
        return LocaleController.instance.isArabic ? tier.nameAr : tier.nameEn;
      }
    }
    return null;
  }

  StagePathTierState _stateFor({
    required int tierRankId,
    required int currentRankId,
    required List<int> upcomingRankIds,
  }) {
    if (tierRankId < currentRankId) return StagePathTierState.completed;
    if (tierRankId == currentRankId) return StagePathTierState.current;
    if (upcomingRankIds.isNotEmpty && tierRankId == upcomingRankIds.first) {
      return StagePathTierState.next;
    }
    if (upcomingRankIds.length > 1 && tierRankId == upcomingRankIds[1]) {
      return StagePathTierState.upcoming;
    }
    return StagePathTierState.locked;
  }

  String? _requirementsPreview({
    required AgentTier tier,
    required List<StagePathSection> sections,
    required StagePathTierState state,
  }) {
    if (state == StagePathTierState.completed) {
      return AppStrings.stageCompletedMessage;
    }
    if (state == StagePathTierState.current) {
      return AppStrings.stageCurrentMessage;
    }

    final requirements = sections
        .where((section) => _isRequirementsSection(section.title))
        .map((section) => section.description)
        .where((text) => text.isNotEmpty)
        .firstOrNull;

    if (requirements != null && requirements.isNotEmpty) {
      return requirements;
    }

    final requirementsAr = tier.requirementsAr;
    if (requirementsAr != null && requirementsAr.isNotEmpty) {
      return requirementsAr;
    }

    return null;
  }

  List<StagePathProgressItem> _buildProgressItems(
    AgentTier tier,
    TradingStatistics stats,
  ) {
    final requirements = LocaleController.instance.isArabic
        ? tier.requirementsAr
        : tier.requirementsAr;

    final criteria =
        AgentTierService.instance.parseUpgradeCriteria(requirements);
    if (criteria == null || !criteria.hasProgressMetrics) return [];

    final items = <StagePathProgressItem>[];

    if (criteria.totalClientsTarget != null) {
      items.add(
        StagePathProgressItem(
          label: criteria.totalClientsLabel ?? AppStrings.clientsUnderAgency,
          current: stats.totalClients,
          target: criteria.totalClientsTarget!,
          icon: StagePathProgressIcon.clients,
        ),
      );
    }

    if (criteria.fundedClientsTarget != null) {
      items.add(
        StagePathProgressItem(
          label:
              criteria.fundedClientsLabel ?? AppStrings.tradingFundedClients,
          current: stats.realFundedClients,
          target: criteria.fundedClientsTarget!,
          icon: StagePathProgressIcon.funded,
        ),
      );
    }

    return items;
  }

  String? _extractArrivalGift(List<StagePathSection> sections) {
    for (final section in sections) {
      final match = RegExp(r'\$[\d,]+').firstMatch(section.description);
      if (match == null) continue;
      final text = section.description.toLowerCase();
      if (text.contains('هدية') ||
          text.contains('arrival gift') ||
          text.contains('gift')) {
        return match.group(0);
      }
    }
    return null;
  }

  bool _isRequirementsSection(String title) {
    final normalized = title.trim().toLowerCase();
    return normalized.contains('requirement') || normalized.contains('متطلب');
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    return iterator.current;
  }
}
