class ClientsFilters {
  const ClientsFilters({
    this.name = '',
    this.accountNumber = '',
    this.country = '',
    this.email = '',
    this.accountsCount = '',
    this.hasBonus,
    this.funded,
    this.isReferred,
    this.kyc,
    this.realFunded,
  });

  final String name;
  final String accountNumber;
  final String country;
  final String email;
  final String accountsCount;
  final bool? hasBonus;
  final bool? funded;
  final bool? isReferred;
  final bool? kyc;
  final bool? realFunded;

  static const empty = ClientsFilters();

  bool get hasActive =>
      name.isNotEmpty ||
      accountNumber.isNotEmpty ||
      country.isNotEmpty ||
      email.isNotEmpty ||
      accountsCount.isNotEmpty ||
      hasBonus != null ||
      funded != null ||
      isReferred != null ||
      kyc != null ||
      realFunded != null;

  ClientsFilters copyWith({
    String? name,
    String? accountNumber,
    String? country,
    String? email,
    String? accountsCount,
    bool? hasBonus,
    bool? funded,
    bool? isReferred,
    bool? kyc,
    bool? realFunded,
    bool clearHasBonus = false,
    bool clearFunded = false,
    bool clearIsReferred = false,
    bool clearKyc = false,
    bool clearRealFunded = false,
  }) {
    return ClientsFilters(
      name: name ?? this.name,
      accountNumber: accountNumber ?? this.accountNumber,
      country: country ?? this.country,
      email: email ?? this.email,
      accountsCount: accountsCount ?? this.accountsCount,
      hasBonus: clearHasBonus ? null : (hasBonus ?? this.hasBonus),
      funded: clearFunded ? null : (funded ?? this.funded),
      isReferred: clearIsReferred ? null : (isReferred ?? this.isReferred),
      kyc: clearKyc ? null : (kyc ?? this.kyc),
      realFunded: clearRealFunded ? null : (realFunded ?? this.realFunded),
    );
  }

  Map<String, dynamic> toApiBody() {
    final body = <String, dynamic>{};

    if (name.isNotEmpty) body['name'] = name;
    if (email.isNotEmpty) body['email'] = email;
    if (country.isNotEmpty) body['country'] = country;

    final accountNum = int.tryParse(accountNumber);
    if (accountNum != null) body['accountNumber'] = accountNum;

    final accountsNum = int.tryParse(accountsCount);
    if (accountsNum != null) body['accounts_count'] = accountsNum;

    if (hasBonus != null) body['has_bonus'] = hasBonus;
    if (funded != null) body['funded'] = funded;
    if (isReferred != null) body['is_referred'] = isReferred;
    if (kyc != null) body['kyc'] = kyc;
    if (realFunded != null) body['real_funded'] = realFunded;

    return body;
  }
}
