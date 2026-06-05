class AuthSession {
  const AuthSession({
    required this.accountNumber,
    required this.token,
    required this.expiresAt,
    required this.clientName,
    required this.agencyName,
    required this.agentName,
  });

  final int accountNumber;
  final String token;
  final String expiresAt;
  final String clientName;
  final String agencyName;
  final String agentName;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accountNumber: json['account_number'] as int,
      token: json['token'] as String,
      expiresAt: json['expires_at'] as String,
      clientName: json['client_name'] as String? ?? '',
      agencyName: json['agency_name'] as String? ?? '',
      agentName: json['agent_name'] as String? ?? '',
    );
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
