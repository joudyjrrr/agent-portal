import '../../../core/locale/app_strings.dart';

enum TimelineSourceFilter {
  all,
  referral,
  transfer,
}

enum TimelineTypeFilter {
  all,
  entry,
  exit,
}

class TimelineFilters {
  const TimelineFilters({
    this.accountNumber = '',
    this.from,
    this.to,
    this.orderDir = 'desc',
    this.sourceFilter = TimelineSourceFilter.all,
    this.typeFilter = TimelineTypeFilter.all,
  });

  final String accountNumber;
  final DateTime? from;
  final DateTime? to;
  final String orderDir;
  final TimelineSourceFilter sourceFilter;
  final TimelineTypeFilter typeFilter;

  static const empty = TimelineFilters();

  bool get hasDateFilter => from != null && to != null;

  bool get hasModalFilters =>
      sourceFilter != TimelineSourceFilter.all ||
      typeFilter != TimelineTypeFilter.all;

  String get filterChipLabel {
    final parts = <String>[];
    if (typeFilter == TimelineTypeFilter.entry) {
      parts.add(AppStrings.timelineIn);
    } else if (typeFilter == TimelineTypeFilter.exit) {
      parts.add(AppStrings.timelineOut);
    }
    if (sourceFilter == TimelineSourceFilter.referral) {
      parts.add(AppStrings.referralBadge);
    } else if (sourceFilter == TimelineSourceFilter.transfer) {
      parts.add(AppStrings.transferBadge);
    }
    return parts.join(' | ');
  }

  TimelineFilters copyWith({
    String? accountNumber,
    DateTime? from,
    DateTime? to,
    String? orderDir,
    TimelineSourceFilter? sourceFilter,
    TimelineTypeFilter? typeFilter,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearAccountNumber = false,
    bool clearModalFilters = false,
  }) {
    return TimelineFilters(
      accountNumber:
          clearAccountNumber ? '' : (accountNumber ?? this.accountNumber),
      from: clearFrom ? null : (from ?? this.from),
      to: clearTo ? null : (to ?? this.to),
      orderDir: orderDir ?? this.orderDir,
      sourceFilter: clearModalFilters
          ? TimelineSourceFilter.all
          : (sourceFilter ?? this.sourceFilter),
      typeFilter: clearModalFilters
          ? TimelineTypeFilter.all
          : (typeFilter ?? this.typeFilter),
    );
  }

  Map<String, dynamic> toApiBody() {
    final body = <String, dynamic>{
      'orderDir': orderDir,
    };

    if (accountNumber.isNotEmpty) {
      body['login'] = accountNumber;
    }
    if (from != null) {
      body['from'] = _formatApiFrom(from!);
    }
    if (to != null) {
      body['to'] = _formatApiTo(to!);
    }

    switch (sourceFilter) {
      case TimelineSourceFilter.referral:
        body['source'] = [0, 2];
      case TimelineSourceFilter.transfer:
        body['source'] = [1];
      case TimelineSourceFilter.all:
        break;
    }

    switch (typeFilter) {
      case TimelineTypeFilter.entry:
        body['type'] = 'in';
      case TimelineTypeFilter.exit:
        body['type'] = 'out';
      case TimelineTypeFilter.all:
        break;
    }

    return body;
  }

  static String _formatApiFrom(DateTime date) {
    return '${date.year}-${date.month}-${date.day} 01:30';
  }

  static String _formatApiTo(DateTime date) {
    return '${date.year}-${date.month}-${date.day} 23:59';
  }

  static String displayChipDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
