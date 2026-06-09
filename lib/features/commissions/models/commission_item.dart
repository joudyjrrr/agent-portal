class CommissionItem {
  const CommissionItem({
    required this.id,
    required this.sourceLogin,
    required this.createdAt,
    required this.symbol,
    required this.profit,
    required this.lot,
  });

  final int id;
  final int sourceLogin;
  final DateTime createdAt;
  final String symbol;
  final String profit;
  final String lot;

  String get displayTime {
    final local = createdAt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final second = local.second.toString().padLeft(2, '0');
    return '$day/$month/$year, $hour:$minute:$second';
  }

  factory CommissionItem.fromJson(Map<String, dynamic> json) {
    return CommissionItem(
      id: _parseInt(json['id']),
      sourceLogin: _parseInt(json['source_login']),
      createdAt: _parseDate(json['created_at']),
      symbol: json['symbol'] as String? ?? '',
      profit: json['profit']?.toString() ?? '0',
      lot: json['lot']?.toString() ?? '0',
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}

class CommissionsPage {
  const CommissionsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.totalProfit,
  });

  final List<CommissionItem> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final String totalProfit;

  factory CommissionsPage.fromJson(Map<String, dynamic> json) {
    final statistics = json['statistics'] is Map<String, dynamic>
        ? json['statistics'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final itemsJson = data['data'];
    final items = <CommissionItem>[];
    if (itemsJson is List) {
      for (final item in itemsJson) {
        if (item is Map<String, dynamic>) {
          items.add(CommissionItem.fromJson(item));
        }
      }
    }

    return CommissionsPage(
      items: items,
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      total: _parseInt(data['total']),
      perPage: _parseInt(data['per_page']),
      totalProfit: statistics['total_profit']?.toString() ?? '0',
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class CommissionsException implements Exception {
  const CommissionsException(this.message);

  final String message;

  @override
  String toString() => message;
}
