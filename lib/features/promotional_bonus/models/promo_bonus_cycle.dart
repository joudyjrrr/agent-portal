import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/utils/date_labels.dart';

enum PromoBonusCycleStatus {
  active(1),
  complete(2),
  pending(3);

  const PromoBonusCycleStatus(this.value);

  final int value;

  static PromoBonusCycleStatus fromValue(int value) {
    for (final status in PromoBonusCycleStatus.values) {
      if (status.value == value) return status;
    }
    return PromoBonusCycleStatus.active;
  }

  String get label => switch (this) {
        PromoBonusCycleStatus.active => AppStrings.active,
        PromoBonusCycleStatus.complete => AppStrings.promoBonusComplete,
        PromoBonusCycleStatus.pending => AppStrings.promoBonusPending,
      };

  bool get isActive => this == PromoBonusCycleStatus.active;
}

class PromoBonusCycle {
  static const int maxBatchesPerCycle = 8;

  const PromoBonusCycle({
    required this.id,
    required this.title,
    required this.status,
    required this.agentId,
    required this.createdAt,
    required this.updatedAt,
    required this.batchesCount,
    this.note,
  });

  final int id;
  final String title;
  final int status;
  final int agentId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int batchesCount;
  final String? note;

  PromoBonusCycleStatus get cycleStatus =>
      PromoBonusCycleStatus.fromValue(status);

  bool canAddBatch({int? loadedBatchesCount}) {
    if (!cycleStatus.isActive) return false;
    final count = loadedBatchesCount ?? batchesCount;
    return count < maxBatchesPerCycle;
  }

  String get displayDate {
    final local = createdAt.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final month = DateLabels.shortMonth(local.month);
    if (LocaleController.instance.isArabic) {
      return '${local.day} $month ${local.year}، $hour:$minute';
    }
    return '${local.day} $month ${local.year}, $hour:$minute';
  }

  factory PromoBonusCycle.fromJson(Map<String, dynamic> json) {
    return PromoBonusCycle(
      id: _parseInt(json['id']),
      title: json['title'] as String? ?? '',
      status: _parseInt(json['status']),
      agentId: _parseInt(json['agent_id']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      batchesCount: _parseInt(json['batches_count']),
      note: json['note'] as String?,
    );
  }

  PromoBonusCycle copyWith({String? title}) {
    return PromoBonusCycle(
      id: id,
      title: title ?? this.title,
      status: status,
      agentId: agentId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      batchesCount: batchesCount,
      note: note,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ??
          DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}

class PromoBonusCyclesPage {
  const PromoBonusCyclesPage({
    required this.cycles,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  final List<PromoBonusCycle> cycles;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  factory PromoBonusCyclesPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final itemsJson = data['data'];
    final cycles = <PromoBonusCycle>[];
    if (itemsJson is List) {
      for (final item in itemsJson) {
        if (item is Map<String, dynamic>) {
          cycles.add(PromoBonusCycle.fromJson(item));
        }
      }
    }

    return PromoBonusCyclesPage(
      cycles: cycles,
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      total: _parseInt(data['total']),
      perPage: _parseInt(data['per_page']),
    );
  }

  PromoBonusCyclesPage copyWith({List<PromoBonusCycle>? cycles}) {
    return PromoBonusCyclesPage(
      cycles: cycles ?? this.cycles,
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
      perPage: perPage,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class PromoBonusException implements Exception {
  const PromoBonusException(this.message);

  final String message;

  @override
  String toString() => message;
}
