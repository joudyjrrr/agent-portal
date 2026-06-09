import '../../../core/utils/date_labels.dart';

class SalaryStatisticsEntry {
  const SalaryStatisticsEntry({
    required this.year,
    required this.month,
    required this.period,
    required this.paidSalary,
    required this.totalPoints,
    required this.totalLot,
  });

  final int year;
  final int month;
  final String period;
  final double paidSalary;
  final double totalPoints;
  final double totalLot;

  String get chartLabel => DateLabels.shortMonth(month);

  factory SalaryStatisticsEntry.fromJson(Map<String, dynamic> json) {
    return SalaryStatisticsEntry(
      year: _parseInt(json['year']),
      month: _parseInt(json['month']),
      period: json['period'] as String? ?? '',
      paidSalary: _parseDouble(json['paid_salary']),
      totalPoints: _parseDouble(json['total_points']),
      totalLot: _parseDouble(json['total_lot']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

class SalaryStatistics {
  const SalaryStatistics({required this.entries});

  final List<SalaryStatisticsEntry> entries;

  SalaryStatisticsEntry? get latest =>
      entries.isEmpty ? null : entries.last;

  bool get hasPaidSalaryData =>
      entries.any((entry) => entry.paidSalary > 0);

  factory SalaryStatistics.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) {
      return const SalaryStatistics(entries: []);
    }

    final entries = data
        .whereType<Map<String, dynamic>>()
        .map(SalaryStatisticsEntry.fromJson)
        .toList();

    return SalaryStatistics(entries: entries);
  }
}
