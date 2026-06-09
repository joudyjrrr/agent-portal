class TopSymbolStat {
  const TopSymbolStat({
    required this.symbol,
    required this.totalLot,
    required this.isMini,
  });

  final String symbol;
  final double totalLot;
  final bool isMini;

  factory TopSymbolStat.fromJson(Map<String, dynamic> json) {
    return TopSymbolStat(
      symbol: json['symbol'] as String? ?? '',
      totalLot: _parseDouble(json['total_lot']),
      isMini: json['is_mini'] == true,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

class TopClientStat {
  const TopClientStat({
    required this.rank,
    required this.clientId,
    required this.clientName,
  });

  final int rank;
  final int clientId;
  final String clientName;

  String get initials {
    final parts = clientName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts.first.isNotEmpty) {
      return parts.first[0].toUpperCase();
    }
    return '?';
  }

  factory TopClientStat.fromJson(Map<String, dynamic> json) {
    return TopClientStat(
      rank: _parseInt(json['rank']),
      clientId: _parseInt(json['client_id']),
      clientName: json['client_name'] as String? ?? '',
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class CommissionLotsStats {
  const CommissionLotsStats({
    required this.symbols,
    required this.clients,
  });

  final List<TopSymbolStat> symbols;
  final List<TopClientStat> clients;

  double get totalSymbolLot =>
      symbols.fold(0, (sum, item) => sum + item.totalLot);

  TopSymbolStat? get topSymbol {
    if (symbols.isEmpty) return null;
    return symbols.reduce(
      (best, item) => item.totalLot > best.totalLot ? item : best,
    );
  }

  factory CommissionLotsStats.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final symbolsJson = data['symbols'];
    final clientsJson = data['clients'];

    final symbols = <TopSymbolStat>[];
    if (symbolsJson is List) {
      for (final item in symbolsJson) {
        if (item is Map<String, dynamic>) {
          symbols.add(TopSymbolStat.fromJson(item));
        }
      }
    }

    final clients = <TopClientStat>[];
    if (clientsJson is List) {
      for (final item in clientsJson) {
        if (item is Map<String, dynamic>) {
          clients.add(TopClientStat.fromJson(item));
        }
      }
    }

    clients.sort((a, b) => a.rank.compareTo(b.rank));
    symbols.sort((a, b) => b.totalLot.compareTo(a.totalLot));

    return CommissionLotsStats(symbols: symbols, clients: clients);
  }
}
