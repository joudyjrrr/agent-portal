import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/utils/date_labels.dart';

enum PromoBonusBatchStatus {
  newBatch(1),
  active(2),
  complete(3);

  const PromoBonusBatchStatus(this.value);

  final int value;

  static PromoBonusBatchStatus fromValue(int value) {
    for (final status in PromoBonusBatchStatus.values) {
      if (status.value == value) return status;
    }
    return PromoBonusBatchStatus.newBatch;
  }

  String get label => switch (this) {
        PromoBonusBatchStatus.newBatch => AppStrings.promoBonusBatchNew,
        PromoBonusBatchStatus.active => AppStrings.promoBonusBatchActive,
        PromoBonusBatchStatus.complete => AppStrings.promoBonusBatchComplete,
      };
}

class PromoBonusBatch {
  const PromoBonusBatch({
    required this.id,
    required this.batchNumber,
    required this.status,
    required this.startAt,
    required this.endAt,
    required this.cycleId,
    required this.createdAt,
    required this.updatedAt,
    required this.beneficiariesCount,
    this.meetUrl,
    this.note,
  });

  final int id;
  final int batchNumber;
  final int status;
  final DateTime startAt;
  final DateTime endAt;
  final int cycleId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int beneficiariesCount;
  final String? meetUrl;
  final String? note;

  PromoBonusBatchStatus get batchStatus =>
      PromoBonusBatchStatus.fromValue(status);

  bool get hasStartDateReached {
    final now = DateTime.now();
    final start = startAt.toLocal();
    final startDate = DateTime(start.year, start.month, start.day);
    final today = DateTime(now.year, now.month, now.day);
    return !startDate.isAfter(today);
  }

  bool get canStartBatch =>
      batchStatus == PromoBonusBatchStatus.newBatch &&
      beneficiariesCount > 0 &&
      hasStartDateReached;

  String get startBatchBlockedReason {
    if (batchStatus != PromoBonusBatchStatus.newBatch) return '';

    final missingBeneficiaries = beneficiariesCount <= 0;
    final startNotReached = !hasStartDateReached;

    if (missingBeneficiaries && startNotReached) {
      return AppStrings.cannotStartBatchNoBeneficiariesAndDate;
    }
    if (missingBeneficiaries) {
      return AppStrings.cannotStartBatchNoBeneficiaries;
    }
    if (startNotReached) {
      return AppStrings.cannotStartBatchDateNotReached;
    }
    return '';
  }

  String get displayStartAt => _formatDateTime(startAt);

  String get displayEndAt => _formatDateTime(endAt);

  factory PromoBonusBatch.fromJson(Map<String, dynamic> json) {
    return PromoBonusBatch(
      id: _parseInt(json['id']),
      batchNumber: _parseInt(json['batch_number']),
      status: _parseInt(json['status']),
      meetUrl: json['meet_url'] as String?,
      startAt: _parseDate(json['start_at']),
      endAt: _parseDate(json['end_at']),
      cycleId: _parseInt(json['cycle_id']),
      note: json['note'] as String?,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      beneficiariesCount: _parseInt(json['beneficiaries_count']),
    );
  }

  static String _formatDateTime(DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final month = DateLabels.shortMonth(local.month);
    if (LocaleController.instance.isArabic) {
      return '${local.day} $month ${local.year}، $hour:$minute';
    }
    return '${local.day} $month ${local.year}, $hour:$minute';
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      final normalized = value.contains('T')
          ? value
          : value.replaceFirst(' ', 'T');
      return DateTime.tryParse(normalized) ??
          DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
