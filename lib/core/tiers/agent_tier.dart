class AgentTierProgram {
  const AgentTierProgram({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.tiers,
  });

  final String id;
  final String labelAr;
  final String labelEn;
  final List<AgentTier> tiers;

  factory AgentTierProgram.fromJson(Map<String, dynamic> json) {
    final programId = json['id'] as String;
    final label = json['label'] as Map<String, dynamic>;
    final programLabelAr = label['ar'] as String;
    final programLabelEn = label['en'] as String? ?? programLabelAr;

    return AgentTierProgram(
      id: programId,
      labelAr: programLabelAr,
      labelEn: programLabelEn,
      tiers: (json['tiers'] as List<dynamic>)
          .map(
            (tier) => AgentTier.fromJson(
              tier as Map<String, dynamic>,
              programId: programId,
              programLabelAr: programLabelAr,
            ),
          )
          .toList(),
    );
  }
}

class AgentTier {
  const AgentTier({
    required this.id,
    required this.agentRankId,
    required this.order,
    required this.nameAr,
    required this.nameEn,
    required this.requirementsAr,
    required this.programId,
    required this.programLabelAr,
  });

  final String id;
  final int agentRankId;
  final int order;
  final String nameAr;
  final String nameEn;
  final String? requirementsAr;
  final String programId;
  final String programLabelAr;

  factory AgentTier.fromJson(
    Map<String, dynamic> json, {
    required String programId,
    required String programLabelAr,
  }) {
    final name = json['name'] as Map<String, dynamic>;
    final requirements = json['requirements'] as Map<String, dynamic>?;

    return AgentTier(
      id: json['id'] as String,
      agentRankId: json['agent_rank_id'] as int,
      order: json['order'] as int,
      nameAr: name['ar'] as String,
      nameEn: name['en'] as String,
      requirementsAr: requirements?['ar'] as String?,
      programId: programId,
      programLabelAr: programLabelAr,
    );
  }
}

class TierUpgradeCriteria {
  const TierUpgradeCriteria({
    this.totalClientsLabel,
    this.totalClientsTarget,
    this.fundedClientsLabel,
    this.fundedClientsTarget,
    this.requirementsText,
  });

  final String? totalClientsLabel;
  final int? totalClientsTarget;
  final String? fundedClientsLabel;
  final int? fundedClientsTarget;
  final String? requirementsText;

  bool get hasProgressMetrics =>
      totalClientsTarget != null || fundedClientsTarget != null;
}

class RankProgressItem {
  const RankProgressItem({
    required this.label,
    required this.current,
    required this.target,
  });

  final String label;
  final int current;
  final int target;

  double get progress =>
      target == 0 ? 0 : (current / target).clamp(0, 1).toDouble();

  String get percentText => '${(progress * 100).round()}%';
}

class AgencyRankCardData {
  const AgencyRankCardData({
    required this.agencyName,
    required this.programBadge,
    required this.currentRankName,
    this.nextRankName,
    this.progressTitle,
    this.progressItems = const [],
    this.requirementsText,
  });

  final String agencyName;
  final String programBadge;
  final String currentRankName;
  final String? nextRankName;
  final String? progressTitle;
  final List<RankProgressItem> progressItems;
  final String? requirementsText;
}
