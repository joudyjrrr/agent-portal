class AuthCheck {
  const AuthCheck({
    required this.agentRankId,
    required this.agencyName,
    required this.agentName,
    required this.accountNumber,
    required this.tour,
    required this.hasSubIb,
    required this.canGivePromoBonus,
  });

  final int agentRankId;
  final String agencyName;
  final String agentName;
  final int accountNumber;

  /// When `false`, the general tour invite should be shown.
  final bool tour;
  final int hasSubIb;
  final int canGivePromoBonus;

  bool get showSubAgents => hasSubIb == 1;
  bool get showPromotionalBonus => canGivePromoBonus == 1;
  bool get showTasksOffers => agentRankId != 1;

  factory AuthCheck.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return AuthCheck(
      agentRankId: _parseInt(data['agent_rank_id']),
      agencyName: data['agency_name'] as String? ?? '',
      agentName: data['agent_name'] as String? ?? '',
      accountNumber: _parseInt(data['account_number'] ?? data['agency_number']),
      tour: _parseBool(data['tour']),
      hasSubIb: _parseInt(data['has_sub_ib']),
      canGivePromoBonus: _parseInt(data['can_give_promo_bonus']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return false;
  }
}

class AuthCheckException implements Exception {
  const AuthCheckException(this.message);

  final String message;

  @override
  String toString() => message;
}
