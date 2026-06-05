class AuthCheck {
  const AuthCheck({
    required this.agentRankId,
    required this.agencyName,
    required this.agentName,
    required this.accountNumber,
  });

  final int agentRankId;
  final String agencyName;
  final String agentName;
  final int accountNumber;

  factory AuthCheck.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return AuthCheck(
      agentRankId: _parseInt(data['agent_rank_id']),
      agencyName: data['agency_name'] as String? ?? '',
      agentName: data['agent_name'] as String? ?? '',
      accountNumber: _parseInt(data['account_number'] ?? data['agency_number']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class AuthCheckException implements Exception {
  const AuthCheckException(this.message);

  final String message;

  @override
  String toString() => message;
}
