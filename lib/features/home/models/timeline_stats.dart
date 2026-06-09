class TimelineDayInOut {
  const TimelineDayInOut({
    required this.date,
    required this.inCount,
    required this.outCount,
  });

  final DateTime date;
  final int inCount;
  final int outCount;
}

class TimelineDayValue {
  const TimelineDayValue({
    required this.date,
    required this.value,
  });

  final DateTime date;
  final int value;
}

class TimelineStats {
  const TimelineStats({
    required this.inOutDays,
    required this.source0Days,
    required this.inTotal,
    required this.outTotal,
    required this.source0Total,
  });

  final List<TimelineDayInOut> inOutDays;
  final List<TimelineDayValue> source0Days;
  final int inTotal;
  final int outTotal;
  final int source0Total;

  int get netTotal => inTotal - outTotal;

  factory TimelineStats.fromJson(Map<String, dynamic> json) {
    final inOutRaw = json['in_out_stats'];
    final source0Raw = json['source_0_stats'];

    final inOutDays = <TimelineDayInOut>[];
    if (inOutRaw is Map<String, dynamic>) {
      for (final entry in inOutRaw.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          inOutDays.add(
            TimelineDayInOut(
              date: _parseDateKey(entry.key),
              inCount: _parseInt(value['in']),
              outCount: _parseInt(value['out']),
            ),
          );
        }
      }
    }

    final source0Days = <TimelineDayValue>[];
    if (source0Raw is Map<String, dynamic>) {
      for (final entry in source0Raw.entries) {
        source0Days.add(
          TimelineDayValue(
            date: _parseDateKey(entry.key),
            value: _parseInt(entry.value),
          ),
        );
      }
    }

    inOutDays.sort((a, b) => a.date.compareTo(b.date));
    source0Days.sort((a, b) => a.date.compareTo(b.date));

    return TimelineStats(
      inOutDays: inOutDays,
      source0Days: source0Days,
      inTotal: _parseInt(json['in_total']),
      outTotal: _parseInt(json['out_total']),
      source0Total: _parseInt(json['source_0_total']),
    );
  }

  static DateTime _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return DateTime.now();
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class TimelineStatsException implements Exception {
  const TimelineStatsException(this.message);

  final String message;

  @override
  String toString() => message;
}
