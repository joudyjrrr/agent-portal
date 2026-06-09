class SubAgentsFilters {
  const SubAgentsFilters({
    this.name = '',
    this.accountNumber = '',
  });

  final String name;
  final String accountNumber;

  static const empty = SubAgentsFilters();

  bool get hasActive => name.isNotEmpty || accountNumber.isNotEmpty;

  String get chipLabel {
    final parts = <String>[];
    if (accountNumber.isNotEmpty) parts.add(accountNumber);
    if (name.isNotEmpty) parts.add(name);
    return parts.join(' | ');
  }

  SubAgentsFilters copyWith({
    String? name,
    String? accountNumber,
    bool clearAll = false,
  }) {
    if (clearAll) return SubAgentsFilters.empty;
    return SubAgentsFilters(
      name: name ?? this.name,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }

  Map<String, dynamic> toApiBody() {
    final body = <String, dynamic>{};
    if (name.isNotEmpty) body['name'] = name;
    final accountNum = int.tryParse(accountNumber);
    if (accountNum != null) body['accountNumber'] = accountNum;
    return body;
  }
}
