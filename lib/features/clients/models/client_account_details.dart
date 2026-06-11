class ClientAccountClient {
  const ClientAccountClient({
    required this.id,
    required this.country,
    required this.registrationDate,
    required this.kycApproved,
    required this.isReferred,
    required this.realFunded,
    required this.funded,
  });

  final int id;
  final String country;
  final String registrationDate;
  final bool kycApproved;
  final bool isReferred;
  final bool realFunded;
  final bool funded;

  factory ClientAccountClient.fromJson(Map<String, dynamic> json) {
    return ClientAccountClient(
      id: _parseInt(json['id']),
      country: json['country'] as String? ?? '',
      registrationDate: json['registration_date'] as String? ?? '',
      kycApproved: _parseBool(json['kyc_approved']),
      isReferred: _parseBool(json['is_referred']),
      realFunded: _parseBool(json['real_funded']),
      funded: _parseBool(json['funded']),
    );
  }
}

class TradingAccountDetail {
  const TradingAccountDetail({
    required this.login,
    required this.name,
    required this.registration,
    required this.lastAccess,
    required this.active,
    required this.balance,
    required this.credit,
    required this.totalCommissions,
  });

  final int login;
  final String name;
  final int registration;
  final int lastAccess;
  final bool active;
  final String balance;
  final String credit;
  final String totalCommissions;

  factory TradingAccountDetail.fromJson(Map<String, dynamic> json) {
    return TradingAccountDetail(
      login: _parseInt(json['login']),
      name: json['name'] as String? ?? '',
      registration: _parseInt(json['registration']),
      lastAccess: _parseInt(json['last_access']),
      active: _parseBool(json['active']),
      balance: json['balance']?.toString() ?? '0',
      credit: json['credit']?.toString() ?? '0',
      totalCommissions: json['total_commissions']?.toString() ?? '0',
    );
  }
}

class ClientAccountDetails {
  const ClientAccountDetails({
    required this.client,
    required this.accounts,
  });

  final ClientAccountClient client;
  final List<TradingAccountDetail> accounts;

  String get displayName =>
      accounts.isNotEmpty ? accounts.first.name : '';

  String get creationDateDisplay {
    final parts = client.registrationDate.split(' ');
    return parts.isNotEmpty ? parts.first : client.registrationDate;
  }

  String get totalCommissionsDisplay {
    final total = accounts.fold<double>(
      0,
      (sum, account) => sum + (_parseDouble(account.totalCommissions)),
    );
    return _formatAmount(total);
  }

  factory ClientAccountDetails.fromJson(Map<String, dynamic> json) {
    final clientJson = json['client'];
    if (clientJson is! Map<String, dynamic>) {
      throw const ClientAccountException('تعذر قراءة بيانات العميل');
    }

    final accounts = <TradingAccountDetail>[];
    final rawAccounts = json['data'];
    if (rawAccounts is List) {
      for (final item in rawAccounts) {
        if (item is Map<String, dynamic>) {
          accounts.add(TradingAccountDetail.fromJson(item));
        }
      }
    }

    return ClientAccountDetails(
      client: ClientAccountClient.fromJson(clientJson),
      accounts: accounts,
    );
  }
}

class ClientAccountException implements Exception {
  const ClientAccountException(this.message);

  final String message;

  @override
  String toString() => message;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

bool _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value == '1' || value.toLowerCase() == 'true';
  return false;
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

String _formatAmount(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}
