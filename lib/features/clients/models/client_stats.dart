class ClientStats {
  const ClientStats({
    required this.verification,
    required this.referralTransfer,
    required this.funding,
    required this.accounts,
    required this.countries,
  });

  final VerificationStats verification;
  final ReferralTransferStats referralTransfer;
  final FundingStats funding;
  final AccountsStats accounts;
  final List<CountryStat> countries;

  factory ClientStats.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return ClientStats(
      verification: VerificationStats.fromJson(
        data['verification'] as Map<String, dynamic>? ?? const {},
      ),
      referralTransfer: ReferralTransferStats.fromJson(
        data['referral_transfer'] as Map<String, dynamic>? ?? const {},
      ),
      funding: FundingStats.fromJson(
        data['funding'] as Map<String, dynamic>? ?? const {},
      ),
      accounts: AccountsStats.fromJson(
        data['accounts'] as Map<String, dynamic>? ?? const {},
      ),
      countries: _parseCountries(data['countries']),
    );
  }

  static List<CountryStat> _parseCountries(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>) CountryStat.fromJson(item),
    ];
  }
}

class VerificationStats {
  const VerificationStats({
    required this.verifiedWithBonus,
    required this.verifiedWithoutBonus,
    required this.notVerified,
  });

  final int verifiedWithBonus;
  final int verifiedWithoutBonus;
  final int notVerified;

  int get total => verifiedWithBonus + verifiedWithoutBonus + notVerified;

  factory VerificationStats.fromJson(Map<String, dynamic> json) {
    return VerificationStats(
      verifiedWithBonus: _parseInt(json['verified_with_bonus']),
      verifiedWithoutBonus: _parseInt(json['verified_without_bonus']),
      notVerified: _parseInt(json['not_verified']),
    );
  }
}

class ReferralTransferStats {
  const ReferralTransferStats({
    required this.referrals,
    required this.transfers,
  });

  final int referrals;
  final int transfers;

  int get total => referrals + transfers;

  factory ReferralTransferStats.fromJson(Map<String, dynamic> json) {
    return ReferralTransferStats(
      referrals: _parseInt(json['referrals']),
      transfers: _parseInt(json['transfers']),
    );
  }
}

class FundingStats {
  const FundingStats({
    required this.fundedWithBalance,
    required this.fundedWithoutBalance,
  });

  final int fundedWithBalance;
  final int fundedWithoutBalance;

  int get total => fundedWithBalance + fundedWithoutBalance;

  factory FundingStats.fromJson(Map<String, dynamic> json) {
    return FundingStats(
      fundedWithBalance: _parseInt(json['funded_with_balance']),
      fundedWithoutBalance: _parseInt(json['funded_without_balance']),
    );
  }
}

class AccountsStats {
  const AccountsStats({
    required this.activeAccounts,
    required this.inactiveAccounts,
  });

  final int activeAccounts;
  final int inactiveAccounts;

  int get total => activeAccounts + inactiveAccounts;

  factory AccountsStats.fromJson(Map<String, dynamic> json) {
    return AccountsStats(
      activeAccounts: _parseInt(json['active_accounts']),
      inactiveAccounts: _parseInt(json['inactive_accounts']),
    );
  }
}

class CountryStat {
  const CountryStat({required this.country, required this.total});

  final String country;
  final int total;

  factory CountryStat.fromJson(Map<String, dynamic> json) {
    return CountryStat(
      country: json['country'] as String? ?? '',
      total: _parseInt(json['total']),
    );
  }
}

class ClientStatsException implements Exception {
  const ClientStatsException(this.message);

  final String message;

  @override
  String toString() => message;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

String formatPercent(int part, int total) {
  if (total == 0) return '0.0%';
  return '${(part / total * 100).toStringAsFixed(1)}%';
}

double percentValue(int part, int total) {
  if (total == 0) return 0;
  return part / total;
}
