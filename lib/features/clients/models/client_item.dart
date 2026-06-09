class ClientItem {
  const ClientItem({
    required this.clientId,
    required this.kycApproved,
    required this.name,
    required this.country,
    required this.registrationDate,
    required this.typeState,
    required this.funded,
    required this.realFunded,
    required this.numberOfAccounts,
    required this.totalBalance,
    required this.totalCommissions,
    required this.isReferred,
  });

  final int clientId;
  final bool kycApproved;
  final String name;
  final String country;
  final String registrationDate;
  final int typeState;
  final bool funded;
  final bool realFunded;
  final int numberOfAccounts;
  final String totalBalance;
  final String totalCommissions;
  final bool isReferred;

  bool get isVerified => kycApproved;
  bool get isDepositingTrader => realFunded;

  String get displayDate {
    final parts = registrationDate.split(' ');
    return parts.isNotEmpty ? parts.first : registrationDate;
  }

  factory ClientItem.fromJson(Map<String, dynamic> json) {
    return ClientItem(
      clientId: _parseInt(json['client_id']),
      kycApproved: _parseBool(json['kyc_approved']),
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
      registrationDate: json['registration_date'] as String? ?? '',
      typeState: _parseInt(json['type_state']),
      funded: _parseBool(json['funded']),
      realFunded: _parseBool(json['real_funded']),
      numberOfAccounts: _parseInt(json['number_of_accounts']),
      totalBalance: json['total_balance']?.toString() ?? '0',
      totalCommissions: json['total_commissions']?.toString() ?? '0',
      isReferred: _parseBool(json['is_referred']),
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

class ClientsPage {
  const ClientsPage({
    required this.clients,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<ClientItem> clients;
  final int currentPage;
  final int lastPage;
  final int total;

  factory ClientsPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final items = data['data'];
    final clients = <ClientItem>[];
    if (items is List) {
      for (final item in items) {
        if (item is Map<String, dynamic>) {
          clients.add(ClientItem.fromJson(item));
        }
      }
    }

    return ClientsPage(
      clients: clients,
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      total: _parseInt(data['total']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class ClientsException implements Exception {
  const ClientsException(this.message);

  final String message;

  @override
  String toString() => message;
}

enum ClientsSortField {
  numberOfAccounts('number_of_accounts'),
  totalBalance('total_balance'),
  totalCommissions('total_commissions'),
  registrationDate('registration_date');

  const ClientsSortField(this.apiValue);

  final String apiValue;
}
