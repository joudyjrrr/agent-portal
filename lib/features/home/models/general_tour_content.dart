import 'package:flutter/material.dart';

import '../../clients/models/clients_tour_content.dart';

class GeneralTourDetailedHint {
  const GeneralTourDetailedHint({
    required this.label,
    required this.prefix,
    required this.suffix,
  });

  final String label;
  final String prefix;
  final String suffix;

  factory GeneralTourDetailedHint.fromJson(Map<String, dynamic> json) {
    return GeneralTourDetailedHint(
      label: json['label'] as String? ?? '',
      prefix: json['prefix'] as String? ?? '',
      suffix: json['suffix'] as String? ?? '',
    );
  }
}

class GeneralTourStep {
  const GeneralTourStep({
    required this.pageIndex,
    required this.stepId,
    required this.content,
    this.fullPage = true,
    this.showHint = true,
    this.targetKey,
  });

  final int pageIndex;
  final String stepId;
  final ClientsTourStepContent content;
  final bool fullPage;
  final bool showHint;
  final GlobalKey? targetKey;
}

class GeneralTourContentPackage {
  const GeneralTourContentPackage({
    required this.home,
    required this.clients,
    required this.commissions,
    required this.stagesPath,
    required this.subAgents,
    required this.referralTransfer,
    required this.financialOperations,
    required this.salaryTasks,
    required this.promotionalBonus,
    required this.detailedHint,
  });

  final ClientsTourContent home;
  final ClientsTourContent clients;
  final ClientsTourContent commissions;
  final ClientsTourContent stagesPath;
  final ClientsTourContent subAgents;
  final ClientsTourContent referralTransfer;
  final ClientsTourContent financialOperations;
  final ClientsTourContent salaryTasks;
  final ClientsTourContent promotionalBonus;
  final GeneralTourDetailedHint detailedHint;
}

class GeneralTourException implements Exception {
  const GeneralTourException(this.message);

  final String message;

  @override
  String toString() => message;
}
