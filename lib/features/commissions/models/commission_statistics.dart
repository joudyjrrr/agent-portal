import '../../../core/utils/date_labels.dart';

class CommissionStatsPoint {
  const CommissionStatsPoint({
    required this.period,
    required this.date,
    required this.totalCommission,
    required this.totalVolume,
    required this.fundedVolume,
  });

  final String period;
  final DateTime date;
  final double totalCommission;
  final double totalVolume;
  final double fundedVolume;

  String get chartLabel => CommissionStatsPage.labelForPeriod(period, date);

  factory CommissionStatsPoint.fromJson(Map<String, dynamic> json) {
    return CommissionStatsPoint(
      period: json['period'] as String? ?? '',
      date: _parseDate(json['date']),
      totalCommission: _parseDouble(json['total_commission']),
      totalVolume: _parseDouble(json['total_volume']),
      fundedVolume: _parseDouble(json['funded_volume']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

class CommissionStatsPage {
  const CommissionStatsPage({
    required this.timeframe,
    required this.count,
    required this.totalPages,
    required this.currentPage,
    required this.points,
  });

  final String timeframe;
  final int count;
  final int totalPages;
  final int currentPage;
  final List<CommissionStatsPoint> points;

  double get totalCommissionSum =>
      points.fold(0, (sum, point) => sum + point.totalCommission);

  factory CommissionStatsPage.fromJson(Map<String, dynamic> json) {
    final items = json['data'];
    final points = <CommissionStatsPoint>[];
    if (items is List) {
      for (final item in items) {
        if (item is Map<String, dynamic>) {
          points.add(CommissionStatsPoint.fromJson(item));
        }
      }
    }

    return CommissionStatsPage(
      timeframe: json['timeframe'] as String? ?? '',
      count: _parseInt(json['count']),
      totalPages: _parseInt(json['total_pages']),
      currentPage: _parseInt(json['current_page'], fallback: 1),
      points: points,
    );
  }

  static String labelForPeriod(String period, DateTime date) {
    final parts = period.split('-');
    if (parts.length == 2) {
      final month = int.tryParse(parts[1]) ?? date.month;
      return DateLabels.monthYear(DateTime(2000, month)).split(' ').first;
    }
    return DateLabels.chartLabel(date);
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}

enum CommissionStatsTimeframe {
  days('days'),
  weeks('weeks'),
  months('months');

  const CommissionStatsTimeframe(this.apiValue);

  final String apiValue;
}

class CommissionStatsException implements Exception {
  const CommissionStatsException(this.message);

  final String message;

  @override
  String toString() => message;
}
