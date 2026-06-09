class CountryFlowStat {
  const CountryFlowStat({
    required this.country,
    required this.inCount,
    required this.outCount,
    required this.net,
  });

  final String country;
  final int inCount;
  final int outCount;
  final int net;

  int get total => inCount + outCount;
}

class AgencyCountryFlowStats {
  const AgencyCountryFlowStats({
    required this.countries,
    required this.from,
    required this.to,
  });

  final List<CountryFlowStat> countries;
  final String from;
  final String to;

  int get totalIn =>
      countries.fold<int>(0, (sum, item) => sum + item.inCount);

  int get totalOut =>
      countries.fold<int>(0, (sum, item) => sum + item.outCount);

  int get grandTotal => totalIn + totalOut;

  double get inPercentage =>
      grandTotal <= 0 ? 0 : (totalIn / grandTotal) * 100;

  double get outPercentage =>
      grandTotal <= 0 ? 0 : (totalOut / grandTotal) * 100;

  factory AgencyCountryFlowStats.fromJson(Map<String, dynamic> json) {
    final rawCountries = json['countries'];
    final countries = <CountryFlowStat>[];

    if (rawCountries is Map<String, dynamic>) {
      for (final entry in rawCountries.entries) {
        if (entry.value is Map<String, dynamic>) {
          final value = entry.value as Map<String, dynamic>;
          countries.add(
            CountryFlowStat(
              country: entry.key,
              inCount: _parseInt(value['in']),
              outCount: _parseInt(value['out']),
              net: _parseInt(value['net']),
            ),
          );
        }
      }
    }

    countries.sort((a, b) => b.total.compareTo(a.total));

    return AgencyCountryFlowStats(
      countries: countries,
      from: json['from'] as String? ?? '',
      to: json['to'] as String? ?? '',
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

class AgencyCountryFlowException implements Exception {
  const AgencyCountryFlowException(this.message);

  final String message;

  @override
  String toString() => message;
}
