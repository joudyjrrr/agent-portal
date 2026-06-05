class TradingStatistics {
  const TradingStatistics({
    required this.totalClients,
    required this.totalAccounts,
    required this.kycClients,
    required this.nonKycClients,
    required this.realFundedClients,
    required this.fundedClients,
    required this.fundedWithBalanceClients,
    required this.fundedWithoutBalanceClients,
    required this.activeAccounts,
    required this.inactiveAccounts,
    required this.agencyName,
    required this.agentName,
    required this.agentRankId,
  });

  final int totalClients;
  final int totalAccounts;
  final int kycClients;
  final int nonKycClients;
  final int realFundedClients;
  final int fundedClients;
  final int fundedWithBalanceClients;
  final int fundedWithoutBalanceClients;
  final int activeAccounts;
  final int inactiveAccounts;
  final String agencyName;
  final String agentName;
  final int agentRankId;

  factory TradingStatistics.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return TradingStatistics(
      totalClients: _parseInt(data['total_clients']),
      totalAccounts: _parseInt(data['total_accounts']),
      kycClients: _parseInt(data['kyc_clients']),
      nonKycClients: _parseInt(data['non_kyc_clients']),
      realFundedClients: _parseInt(data['real_funded_clients']),
      fundedClients: _parseInt(data['funded_clients']),
      fundedWithBalanceClients: _parseInt(
        data['funded_with_balance'] ??
            data['funded_with_balance_clients'] ??
            data['clients_with_balance'],
      ),
      fundedWithoutBalanceClients: _parseInt(
        data['funded_without_balance'] ??
            data['funded_without_balance_clients'] ??
            data['clients_without_balance'],
      ),
      activeAccounts: _parseInt(data['active_accounts']),
      inactiveAccounts: _parseInt(data['inactive_accounts']),
      agencyName: data['agency_name'] as String? ?? '',
      agentName: data['agent_name'] as String? ?? '',
      agentRankId: _parseInt(data['agent_rank_id']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class TradingStatisticsException implements Exception {
  const TradingStatisticsException(this.message);

  final String message;

  @override
  String toString() => message;
}
