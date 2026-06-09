class SubAgentItem {
  const SubAgentItem({
    required this.clientId,
    required this.kycApproved,
    required this.name,
    required this.country,
    required this.registrationDate,
    required this.typeState,
    required this.numberOfAccounts,
    required this.totalBalance,
    required this.totalCommissions,
    required this.isReferred,
    required this.subAccountsNumber,
    required this.subClientNumber,
  });

  final int clientId;
  final bool kycApproved;
  final String name;
  final String country;
  final String registrationDate;
  final int typeState;
  final int numberOfAccounts;
  final String totalBalance;
  final String totalCommissions;
  final bool isReferred;
  final int subAccountsNumber;
  final int subClientNumber;

  bool get isVerified => kycApproved;

  factory SubAgentItem.fromJson(Map<String, dynamic> json) {
    return SubAgentItem(
      clientId: _parseInt(json['client_id']),
      kycApproved: _parseBool(json['kyc_approved']),
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
      registrationDate: json['registration_date'] as String? ?? '',
      typeState: _parseInt(json['type_state']),
      numberOfAccounts: _parseInt(json['number_of_accounts']),
      totalBalance: json['total_balance']?.toString() ?? '0',
      totalCommissions: json['total_commissions']?.toString() ?? '0',
      isReferred: _parseBool(json['is_referred']),
      subAccountsNumber: _parseInt(json['sub_accounts_number']),
      subClientNumber: _parseInt(json['sub_client_number']),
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
    if (value is int) return value == 1;
    if (value is String) return value == '1' || value.toLowerCase() == 'true';
    return false;
  }
}

class SubAgentsPage {
  const SubAgentsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  final List<SubAgentItem> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  factory SubAgentsPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawItems = data['data'];
    final items = <SubAgentItem>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) {
          items.add(SubAgentItem.fromJson(item));
        }
      }
    }

    final parsedTotal = _parseInt(data['total']);
    final to = _parseInt(data['to']);

    return SubAgentsPage(
      items: items,
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      total: parsedTotal == 0 ? to : parsedTotal,
      perPage: _parseInt(data['per_page']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class SubAgentsException implements Exception {
  const SubAgentsException(this.message);

  final String message;

  @override
  String toString() => message;
}
