import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';

enum TransactionType {
  withdrawal(12),
  deposit(13),
  transfer(14);

  const TransactionType(this.value);

  final int value;

  static TransactionType fromValue(int value) {
    for (final type in TransactionType.values) {
      if (type.value == value) return type;
    }
    return TransactionType.transfer;
  }

  String get label => switch (this) {
        TransactionType.withdrawal => AppStrings.withdrawLabel,
        TransactionType.deposit => AppStrings.depositLabel,
        TransactionType.transfer => AppStrings.transferBadge,
      };

  IconData get icon => switch (this) {
        TransactionType.withdrawal => Icons.arrow_upward_rounded,
        TransactionType.deposit => Icons.arrow_downward_rounded,
        TransactionType.transfer => Icons.swap_horiz_rounded,
      };

  Color get badgeBackground => switch (this) {
        TransactionType.withdrawal => const Color(0xFF3F1418),
        TransactionType.deposit => const Color(0xFF0B343F),
        TransactionType.transfer => const Color(0xFF1E3A8A),
      };

  Color get badgeText => switch (this) {
        TransactionType.withdrawal => const Color(0xFFFCA5A5),
        TransactionType.deposit => const Color(0xFF4ADE80),
        TransactionType.transfer => const Color(0xFF93C5FD),
      };

  Color get badgeBorder => badgeText.withValues(alpha: 0.35);
}

class FinancialTransaction {
  const FinancialTransaction({
    required this.type,
    required this.amount,
    required this.fromAccount,
    required this.toAccount,
    required this.createdAt,
    this.commission,
    this.deductedCommissions,
  });

  final int type;
  final String amount;
  final String fromAccount;
  final String toAccount;
  final DateTime createdAt;
  final String? commission;
  final String? deductedCommissions;

  String get typeLabel => transactionType.label;

  TransactionType get transactionType => TransactionType.fromValue(type);

  String get displayAmount => '$amount USD';

  String get displayDate {
    final value = createdAt.toLocal();
    final year = value.year;
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    final second = value.second.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute:$second';
  }

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    return FinancialTransaction(
      type: _parseInt(json['type']),
      amount: json['amount']?.toString() ?? '0.00',
      fromAccount: json['from_account']?.toString() ?? '',
      toAccount: json['to_account']?.toString() ?? '',
      createdAt: _parseDate(json['created_at']),
      commission: json['commission']?.toString(),
      deductedCommissions: json['deducted_commissions']?.toString(),
    );
  }
}

class FinancialTransactionsPage {
  const FinancialTransactionsPage({
    required this.transactions,
    required this.balance,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
  });

  final List<FinancialTransaction> transactions;
  final String balance;
  final int currentPage;
  final int lastPage;
  final int perPage;

  factory FinancialTransactionsPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final itemsJson = data['data'];
    final transactions = <FinancialTransaction>[];
    if (itemsJson is List) {
      for (final item in itemsJson) {
        if (item is Map<String, dynamic>) {
          transactions.add(FinancialTransaction.fromJson(item));
        }
      }
    }

    return FinancialTransactionsPage(
      transactions: transactions,
      balance: json['balance']?.toString() ?? '0.00',
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      perPage: _parseInt(data['per_page']),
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

class FinancialTransactionsException implements Exception {
  const FinancialTransactionsException(this.message);

  final String message;

  @override
  String toString() => message;
}
