import 'dart:convert';

import 'package:flutter/services.dart';

import '../locale/app_strings.dart';
import '../locale/locale_controller.dart';
import '../../features/home/models/trading_statistics.dart';
import 'agent_tier.dart';

class AgentTierService {
  AgentTierService._();

  static final AgentTierService instance = AgentTierService._();

  static const _assetPath = 'lib/core/storage/agent-tiers.json';

  List<AgentTier>? _tiers;
  List<AgentTierProgram>? _programs;

  List<AgentTierProgram> get programs => _programs ?? const [];

  Future<void> ensureLoaded() async {
    if (_tiers != null) return;

    final raw = await rootBundle.loadString(_assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final programs = <AgentTierProgram>[];
    final tiers = <AgentTier>[];

    for (final programJson in json['programs'] as List<dynamic>) {
      final programMap = programJson as Map<String, dynamic>;
      final programId = programMap['id'] as String;
      final programLabelAr = (programMap['label'] as Map<String, dynamic>)['ar'] as String;
      final programLabelEn =
          (programMap['label'] as Map<String, dynamic>)['en'] as String? ??
              programLabelAr;

      final programTiers = <AgentTier>[];
      for (final tierJson in programMap['tiers'] as List<dynamic>) {
        final tier = AgentTier.fromJson(
          tierJson as Map<String, dynamic>,
          programId: programId,
          programLabelAr: programLabelAr,
        );
        programTiers.add(tier);
        tiers.add(tier);
      }

      programs.add(
        AgentTierProgram(
          id: programId,
          labelAr: programLabelAr,
          labelEn: programLabelEn,
          tiers: programTiers,
        ),
      );
    }

    _programs = programs;
    _tiers = tiers;
  }

  Future<AgentTier?> findTierByRankId(int agentRankId) async {
    await ensureLoaded();
    for (final tier in _tiers!) {
      if (tier.agentRankId == agentRankId) return tier;
    }
    return null;
  }

  Future<AgentTier?> findNextTier(AgentTier currentTier) async {
    await ensureLoaded();
    final program = _programs!.firstWhere(
      (item) => item.id == currentTier.programId,
    );

    AgentTier? nextTier;
    for (final tier in program.tiers) {
      if (tier.order > currentTier.order &&
          (nextTier == null || tier.order < nextTier.order)) {
        nextTier = tier;
      }
    }
    return nextTier;
  }

  Future<AgencyRankCardData> buildRankCardData({
    required int agentRankId,
    required String agencyName,
    required TradingStatistics stats,
  }) async {
    await ensureLoaded();

    final currentTier = await findTierByRankId(agentRankId);
    final nextTier =
        currentTier == null ? null : await findNextTier(currentTier);

    if (currentTier == null) {
      return AgencyRankCardData(
        agencyName: agencyName,
        programBadge: AppStrings.agency,
        currentRankName: '—',
        nextRankName: nextTier?.nameAr,
        requirementsText: nextTier?.requirementsAr,
      );
    }

    final badge = _programBadge(currentTier);
    final criteria = nextTier == null
        ? null
        : parseUpgradeCriteria(nextTier.requirementsAr);
    final progressItems = _buildProgressItems(criteria, stats);

    return AgencyRankCardData(
      agencyName: agencyName.isNotEmpty ? agencyName : stats.agencyName,
      programBadge: badge,
      currentRankName: _tierName(currentTier),
      nextRankName: nextTier == null ? null : _tierName(nextTier),
      progressTitle: nextTier == null
          ? null
          : AppStrings.progressTowards(_tierName(nextTier)),
      progressItems: progressItems,
      requirementsText: criteria?.hasProgressMetrics == true
          ? null
          : nextTier?.requirementsAr,
    );
  }

  String _tierName(AgentTier tier) =>
      LocaleController.instance.isArabic ? tier.nameAr : tier.nameEn;

  String _programBadge(AgentTier tier) {
    if (tier.programId == 'exclusive') return AppStrings.exclusiveBadge;
    if (tier.programLabelAr.isEmpty) return AppStrings.agency;
    return LocaleController.instance.isArabic
        ? tier.programLabelAr
        : tier.programLabelAr;
  }

  List<RankProgressItem> _buildProgressItems(
    TierUpgradeCriteria? criteria,
    TradingStatistics stats,
  ) {
    if (criteria == null || !criteria.hasProgressMetrics) return [];

    final items = <RankProgressItem>[];

    if (criteria.totalClientsTarget != null) {
      items.add(
        RankProgressItem(
          label: criteria.totalClientsLabel ?? AppStrings.clientsUnderAgency,
          current: stats.totalClients,
          target: criteria.totalClientsTarget!,
        ),
      );
    }

    if (criteria.fundedClientsTarget != null) {
      items.add(
        RankProgressItem(
          label: criteria.fundedClientsLabel ?? AppStrings.tradingFundedClients,
          current: stats.realFundedClients,
          target: criteria.fundedClientsTarget!,
        ),
      );
    }

    return items;
  }

  TierUpgradeCriteria? parseUpgradeCriteria(String? requirementsAr) {
    if (requirementsAr == null || requirementsAr.isEmpty) return null;

    final underAgency = RegExp(
      r'([\d,]+)\s*عميل تحت الوكالة.*?([\d,]+)\s*عميل مودع',
    ).firstMatch(requirementsAr);
    if (underAgency != null) {
      return TierUpgradeCriteria(
        totalClientsLabel: AppStrings.clientsUnderAgency,
        totalClientsTarget: _parseNumber(underAgency.group(1)!),
        fundedClientsLabel: AppStrings.tradingFundedClients,
        fundedClientsTarget: _parseNumber(underAgency.group(2)!),
      );
    }

    final mixedClients = RegExp(
      r'([\d,]+)\s*عميل \(مودعين أو غير مودعين\).*?([\d,]+)\s*عميل مودع',
    ).firstMatch(requirementsAr);
    if (mixedClients != null) {
      return TierUpgradeCriteria(
        totalClientsLabel: AppStrings.clientsUnderAgency,
        totalClientsTarget: _parseNumber(mixedClients.group(1)!),
        fundedClientsLabel: AppStrings.tradingFundedClients,
        fundedClientsTarget: _parseNumber(mixedClients.group(2)!),
      );
    }

    final depositingOnly = RegExp(
      r'([\d,]+)\s*عملاء مودعين.*?([\d,]+)\s*عميل غير مودع',
    ).firstMatch(requirementsAr);
    if (depositingOnly != null) {
      return TierUpgradeCriteria(
        fundedClientsLabel: AppStrings.depositingClients,
        fundedClientsTarget: _parseNumber(depositingOnly.group(1)!),
        totalClientsLabel: AppStrings.nonDepositingClients,
        totalClientsTarget: _parseNumber(depositingOnly.group(2)!),
      );
    }

    return TierUpgradeCriteria(requirementsText: requirementsAr);
  }

  int _parseNumber(String value) =>
      int.parse(value.replaceAll(',', '').trim());

  String formatCount(int value) {
    final text = value.abs().toString();
    final buffer = StringBuffer();
    if (value < 0) buffer.write('-');

    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(text[i]);
    }

    return buffer.toString();
  }
}
