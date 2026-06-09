class CommissionsFilters {
  const CommissionsFilters({
    this.accountNumber = '',
    this.from,
    this.to,
  });

  final String accountNumber;
  final DateTime? from;
  final DateTime? to;

  static const empty = CommissionsFilters();

  bool get hasActive =>
      accountNumber.isNotEmpty || from != null || to != null;

  bool get hasDateFilter => from != null && to != null;

  CommissionsFilters copyWith({
    String? accountNumber,
    DateTime? from,
    DateTime? to,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearAccountNumber = false,
  }) {
    return CommissionsFilters(
      accountNumber:
          clearAccountNumber ? '' : (accountNumber ?? this.accountNumber),
      from: clearFrom ? null : (from ?? this.from),
      to: clearTo ? null : (to ?? this.to),
    );
  }

  Map<String, dynamic> toApiBody() {
    final body = <String, dynamic>{};

    if (accountNumber.isNotEmpty) {
      body['source_login'] = accountNumber;
    }
    if (from != null) {
      body['from'] = formatApiFrom(from!);
    }
    if (to != null) {
      body['to'] = formatApiTo(to!);
    }

    return body;
  }

  static String formatApiFrom(DateTime date) {
    return '${date.year}-${date.month}-${date.day} 01:30';
  }

  static String formatApiTo(DateTime date) {
    return '${date.year}-${date.month}-${date.day} 23:59';
  }

  static String displayChipDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
