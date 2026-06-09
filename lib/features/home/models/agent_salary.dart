class AgentSalary {
  const AgentSalary({
    required this.baseSalary,
    required this.salary,
    required this.lot,
    required this.lotsReward,
    required this.lotTarget,
    required this.points,
    required this.pointsTarget,
    required this.hasPendingPublishingSubmissions,
    required this.sent,
    required this.sentTarget,
    required this.canApply,
  });

  final num baseSalary;
  final num salary;
  final num lot;
  final num lotsReward;
  final num lotTarget;
  final num points;
  final num pointsTarget;
  final bool hasPendingPublishingSubmissions;
  final num sent;
  final num sentTarget;
  final num canApply;

  double get pointsProgress =>
      pointsTarget == 0 ? 0 : (points / pointsTarget).clamp(0, 1).toDouble();

  double get lotProgress =>
      lotTarget == 0 ? 0 : (lot / lotTarget).clamp(0, 1).toDouble();

  double get salaryProgress =>
      baseSalary == 0 ? 0 : (salary / baseSalary).clamp(0, 1).toDouble();

  factory AgentSalary.fromJson(Map<String, dynamic> json) {
    return AgentSalary(
      baseSalary: json['base_salary'] as num? ?? 0,
      salary: json['salary'] as num? ?? 0,
      lot: json['lot'] as num? ?? 0,
      lotsReward: json['lots_reward'] as num? ?? 0,
      lotTarget: json['lot_target'] as num? ?? 0,
      points: json['points'] as num? ?? 0,
      pointsTarget: json['points_target'] as num? ?? 0,
      hasPendingPublishingSubmissions:
          json['has_pending_publishing_submissions'] == true,
      sent: json['sent'] as num? ?? json['published_sent'] as num? ?? 0,
      sentTarget:
          json['sent_target'] as num? ?? json['published_target'] as num? ?? 0,
      canApply: json['can_apply'] as num? ?? json['available_to_apply'] as num? ?? 0,
    );
  }
}

class AgentSalaryException implements Exception {
  const AgentSalaryException(this.message);

  final String message;

  @override
  String toString() => message;
}
