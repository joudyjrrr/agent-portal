enum ClientStatCategory { total, approved, bonus, rejected }

enum AccountStatMode { net, inFlow, outFlow }

enum AccountInSubCategory { initial, secondary, transfer, totalIn }

enum AccountOutSubCategory { transfer, totalOut }

class CountryCount {
  const CountryCount({required this.country, required this.count});

  final String country;
  final int count;
}

class StatBucket {
  const StatBucket({required this.total, required this.countries});

  final int total;
  final List<CountryCount> countries;

  static const empty = StatBucket(total: 0, countries: []);

  factory StatBucket.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return StatBucket.empty;
    return StatBucket(
      total: _parseInt(json['total']),
      countries: _parseCountries(json['countries']),
    );
  }
}

class ClientsStatistics {
  const ClientsStatistics({
    required this.total,
    required this.approved,
    required this.bonus,
    required this.rejected,
  });

  final StatBucket total;
  final StatBucket approved;
  final StatBucket bonus;
  final StatBucket rejected;

  StatBucket bucketFor(ClientStatCategory category) {
    return switch (category) {
      ClientStatCategory.total => total,
      ClientStatCategory.approved => approved,
      ClientStatCategory.bonus => bonus,
      ClientStatCategory.rejected => rejected,
    };
  }

  factory ClientsStatistics.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const ClientsStatistics(
        total: StatBucket.empty,
        approved: StatBucket.empty,
        bonus: StatBucket.empty,
        rejected: StatBucket.empty,
      );
    }

    return ClientsStatistics(
      total: StatBucket.fromJson(json['total']),
      approved: StatBucket.fromJson(json['approved']),
      bonus: StatBucket.fromJson(json['bonus']),
      rejected: StatBucket.fromJson(json['rejected']),
    );
  }
}

class AccountsInStatistics {
  const AccountsInStatistics({
    required this.initial,
    required this.secondary,
    required this.transfer,
    required this.totalIn,
  });

  final StatBucket initial;
  final StatBucket secondary;
  final StatBucket transfer;
  final StatBucket totalIn;

  StatBucket bucketFor(AccountInSubCategory category) {
    return switch (category) {
      AccountInSubCategory.initial => initial,
      AccountInSubCategory.secondary => secondary,
      AccountInSubCategory.transfer => transfer,
      AccountInSubCategory.totalIn => totalIn,
    };
  }

  factory AccountsInStatistics.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const AccountsInStatistics(
        initial: StatBucket.empty,
        secondary: StatBucket.empty,
        transfer: StatBucket.empty,
        totalIn: StatBucket.empty,
      );
    }

    return AccountsInStatistics(
      initial: StatBucket.fromJson(json['initial']),
      secondary: StatBucket.fromJson(json['secondary']),
      transfer: StatBucket.fromJson(json['transfer']),
      totalIn: StatBucket.fromJson(json['total_in']),
    );
  }
}

class AccountsOutStatistics {
  const AccountsOutStatistics({
    required this.transfer,
    required this.totalOut,
  });

  final StatBucket transfer;
  final StatBucket totalOut;

  StatBucket bucketFor(AccountOutSubCategory category) {
    return switch (category) {
      AccountOutSubCategory.transfer => transfer,
      AccountOutSubCategory.totalOut => totalOut,
    };
  }

  factory AccountsOutStatistics.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const AccountsOutStatistics(
        transfer: StatBucket.empty,
        totalOut: StatBucket.empty,
      );
    }

    return AccountsOutStatistics(
      transfer: StatBucket.fromJson(json['transfer']),
      totalOut: StatBucket.fromJson(json['total_out']),
    );
  }
}

class AccountsStatistics {
  const AccountsStatistics({
    required this.inStats,
    required this.outStats,
    required this.net,
  });

  final AccountsInStatistics inStats;
  final AccountsOutStatistics outStats;
  final StatBucket net;

  factory AccountsStatistics.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const AccountsStatistics(
        inStats: AccountsInStatistics(
          initial: StatBucket.empty,
          secondary: StatBucket.empty,
          transfer: StatBucket.empty,
          totalIn: StatBucket.empty,
        ),
        outStats: AccountsOutStatistics(
          transfer: StatBucket.empty,
          totalOut: StatBucket.empty,
        ),
        net: StatBucket.empty,
      );
    }

    return AccountsStatistics(
      inStats: AccountsInStatistics.fromJson(json['in']),
      outStats: AccountsOutStatistics.fromJson(json['out']),
      net: StatBucket.fromJson(json['total']),
    );
  }
}

class AgencyStatistics {
  const AgencyStatistics({
    required this.clients,
    required this.accounts,
    required this.from,
    required this.to,
  });

  final ClientsStatistics clients;
  final AccountsStatistics accounts;
  final String from;
  final String to;

  factory AgencyStatistics.fromJson(Map<String, dynamic> json) {
    return AgencyStatistics(
      clients: ClientsStatistics.fromJson(json['clients']),
      accounts: AccountsStatistics.fromJson(json['accounts']),
      from: json['from'] as String? ?? '',
      to: json['to'] as String? ?? '',
    );
  }
}

List<CountryCount> _parseCountries(dynamic raw) {
  if (raw is Map<String, dynamic>) {
    final countries = raw.entries
        .map(
          (entry) => CountryCount(
            country: entry.key,
            count: _parseInt(entry.value),
          ),
        )
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    return countries;
  }
  return [];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

class AgencyStatisticsException implements Exception {
  const AgencyStatisticsException(this.message);

  final String message;

  @override
  String toString() => message;
}
