import '../../../core/locale/app_strings.dart';

enum TimelineSource {
  initial(0),
  transfer(1),
  secondary(2);

  const TimelineSource(this.value);

  final int value;

  static TimelineSource fromValue(int value) {
    return TimelineSource.values.firstWhere(
      (item) => item.value == value,
      orElse: () => TimelineSource.initial,
    );
  }

  String get label => switch (this) {
        TimelineSource.initial => AppStrings.referralBadge,
        TimelineSource.transfer => AppStrings.transferBadge,
        TimelineSource.secondary => AppStrings.secondaryReferralBadge,
      };
}

enum TimelineEntryType {
  entry('in'),
  exit('out');

  const TimelineEntryType(this.apiValue);

  final String apiValue;

  static TimelineEntryType fromApi(String value) {
    return value.toLowerCase() == 'out'
        ? TimelineEntryType.exit
        : TimelineEntryType.entry;
  }

  String get label => switch (this) {
        TimelineEntryType.entry => AppStrings.timelineIn,
        TimelineEntryType.exit => AppStrings.timelineOut,
      };
}

class TimelinePeriodStats {
  const TimelinePeriodStats({required this.inCount, required this.outCount});

  final int inCount;
  final int outCount;

  factory TimelinePeriodStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const TimelinePeriodStats(inCount: 0, outCount: 0);
    }
    return TimelinePeriodStats(
      inCount: _parseInt(json['in']),
      outCount: _parseInt(json['out']),
    );
  }
}

class TimelineSummaryStats {
  const TimelineSummaryStats({
    required this.today,
    required this.week,
    required this.month,
  });

  final TimelinePeriodStats today;
  final TimelinePeriodStats week;
  final TimelinePeriodStats month;

  factory TimelineSummaryStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return TimelineSummaryStats.empty;
    }

    return TimelineSummaryStats(
      today: TimelinePeriodStats.fromJson(
        json['today'] as Map<String, dynamic>?,
      ),
      week: TimelinePeriodStats.fromJson(
        json['week'] as Map<String, dynamic>?,
      ),
      month: TimelinePeriodStats.fromJson(
        json['month'] as Map<String, dynamic>?,
      ),
    );
  }

  static const empty = TimelineSummaryStats(
    today: TimelinePeriodStats(inCount: 0, outCount: 0),
    week: TimelinePeriodStats(inCount: 0, outCount: 0),
    month: TimelinePeriodStats(inCount: 0, outCount: 0),
  );
}

class TimelineItem {
  const TimelineItem({
    required this.login,
    required this.date,
    required this.type,
    required this.source,
  });

  final String login;
  final DateTime date;
  final TimelineEntryType type;
  final TimelineSource source;

  String get displayDate {
    final local = date.toLocal();
    final year = local.year;
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final second = local.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second $year-$month-$day';
  }

  factory TimelineItem.fromJson(Map<String, dynamic> json) {
    return TimelineItem(
      login: json['login']?.toString() ?? '',
      date: _parseDate(json['date']),
      type: TimelineEntryType.fromApi(json['type'] as String? ?? 'in'),
      source: TimelineSource.fromValue(_parseInt(json['source'])),
    );
  }
}

class TimelinePage {
  const TimelinePage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.stats,
  });

  final List<TimelineItem> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final TimelineSummaryStats stats;

  factory TimelinePage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final itemsJson = data['data'];
    final items = <TimelineItem>[];
    if (itemsJson is List) {
      for (final item in itemsJson) {
        if (item is Map<String, dynamic>) {
          items.add(TimelineItem.fromJson(item));
        }
      }
    }

    return TimelinePage(
      items: items,
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      total: _parseInt(data['total']),
      perPage: _parseInt(data['per_page']),
      stats: TimelineSummaryStats.fromJson(
        data['stats'] as Map<String, dynamic>?,
      ),
    );
  }
}

DateTime _parseDate(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value.replaceFirst(' ', 'T')) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

class TimelineException implements Exception {
  const TimelineException(this.message);

  final String message;

  @override
  String toString() => message;
}
