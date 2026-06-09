import '../../../core/locale/app_strings.dart';

enum TransactionDirectionFilter {
  all,
  deposit,
  withdraw,
}

class FinancialTransactionsFilters {
  const FinancialTransactionsFilters({
    this.direction = TransactionDirectionFilter.all,
    this.from,
    this.to,
  });

  final TransactionDirectionFilter direction;
  final DateTime? from;
  final DateTime? to;

  static const empty = FinancialTransactionsFilters();

  bool get hasDateFilter => from != null && to != null;

  bool get hasDirectionFilter => direction != TransactionDirectionFilter.all;

  bool get hasActiveFilters => hasDateFilter || hasDirectionFilter;

  String get directionLabel => switch (direction) {
        TransactionDirectionFilter.all => AppStrings.allFilter,
        TransactionDirectionFilter.deposit => AppStrings.depositLabel,
        TransactionDirectionFilter.withdraw => AppStrings.withdrawLabel,
      };

  String get directionChipLabel => switch (direction) {
        TransactionDirectionFilter.deposit => AppStrings.depositLabel,
        TransactionDirectionFilter.withdraw => AppStrings.withdrawLabel,
        TransactionDirectionFilter.all => '',
      };

  FinancialTransactionsFilters copyWith({
    TransactionDirectionFilter? direction,
    DateTime? from,
    DateTime? to,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearDirection = false,
  }) {
    return FinancialTransactionsFilters(
      direction: clearDirection
          ? TransactionDirectionFilter.all
          : (direction ?? this.direction),
      from: clearFrom ? null : (from ?? this.from),
      to: clearTo ? null : (to ?? this.to),
    );
  }

  Map<String, dynamic> toApiBody() {
    final body = <String, dynamic>{};
    if (direction == TransactionDirectionFilter.deposit) {
      body['direction'] = 'in';
    } else if (direction == TransactionDirectionFilter.withdraw) {
      body['direction'] = 'out';
    }
    if (from != null) {
      body['from'] = _formatFrom(from!);
    }
    if (to != null) {
      body['to'] = _formatTo(to!);
    }
    return body;
  }

  static String displayChipDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  String get dateChipLabel {
    if (!hasDateFilter) return '';
    return '${displayChipDate(from!)} ${AppStrings.dateRangeTo} ${displayChipDate(to!)}';
  }

  static String _formatFrom(DateTime date) {
    return '${date.year}-${date.month}-${date.day} 00:00';
  }

  static String _formatTo(DateTime date) {
    return '${date.year}-${date.month}-${date.day} 23:59';
  }
}
