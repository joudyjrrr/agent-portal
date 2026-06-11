import 'company_request.dart';

class PublishingTask {
  const PublishingTask({
    required this.id,
    required this.name,
    required this.period,
    required this.requiredMonthly,
    required this.submittedCount,
    required this.remaining,
    required this.canSubmit,
    required this.allowedPlatforms,
    this.companyRequests = const [],
  });

  final int? id;
  final String name;
  final String period;
  final int requiredMonthly;
  final int submittedCount;
  final int remaining;
  final bool canSubmit;
  final List<int> allowedPlatforms;
  final List<CompanyRequest> companyRequests;

  bool get hasCompanyRequests => companyRequests.isNotEmpty;

  double get progress {
    if (requiredMonthly <= 0) return 0;
    return (submittedCount / requiredMonthly).clamp(0, 1).toDouble();
  }

  int get progressPercent => (progress * 100).round();

  int? get taskPoints => getTaskPoints(name);

  static int? getTaskPoints(String? taskName) {
    if (taskName == null || taskName.trim().isEmpty) return null;
    final name = taskName.trim();

    if (name.contains('اثبات') ||
        name.contains('الترحيبي') ||
        name.contains('بونص ترحيبي')) {
      return 12;
    }
    if (name.contains('ريلز') ||
        name.contains('ريلزات') ||
        name.contains('تفاعلي')) {
      return 8;
    }
    if (name.contains('ندوة') || name.contains('ندوات')) {
      return 10;
    }
    if (name.contains('تعاون')) {
      return 10;
    }
    if (name.contains('طلبات') && name.contains('الشركة')) {
      return 10;
    }
    if (name.contains('اليومي') ||
        name.contains('النشر اليومي') ||
        name.contains('المنشورات اليومية')) {
      return 12;
    }
    if (name.contains('اختيار') ||
        name.contains('انزو') ||
        name.contains('إنزو') ||
        name.contains('اسباب') ||
        name.contains('أسباب')) {
      return 12;
    }
    if (name.contains('الأسبوعي') ||
        name.contains('الاسبوعي') ||
        name.contains('التحليل')) {
      return 12;
    }
    if (name.contains('المدرسة') ||
        name.contains('تعليمي') ||
        name.contains('تعليمية') ||
        name.contains('المادة التعليمية')) {
      return 12;
    }
    if (name.contains('سحب') || name.contains('السحب')) {
      return 12;
    }
    return null;
  }

  static int compareForDisplay(PublishingTask a, PublishingTask b) {
    if (a.period == 'day' && b.period != 'day') return -1;
    if (a.period != 'day' && b.period == 'day') return 1;
    return (a.id ?? 9999).compareTo(b.id ?? 9999);
  }

  bool get opensStandardSubmitDialog {
    if (isDailyPost) return false;
    final normalized = name.trim();
    if (normalized.contains('التحليل الأسبوعي') ||
        normalized.contains('التحليل الاسبوعي')) {
      return false;
    }
    return true;
  }

  bool get isDailyPost => period == 'day';

  bool get isWeeklyAnalysis {
    final normalized = name.trim();
    return normalized.contains('التحليل الأسبوعي') ||
        normalized.contains('التحليل الاسبوعي');
  }

  /// Maps a publishing task to tour content keys from the API.
  String? get tourCardKey {
    if (isDailyPost) return 'dailyPosts';
    if (isWeeklyAnalysis) return 'weeklyAnalysis';

    final normalized = name.trim();
    if (normalized.contains('ندوة')) return 'seminar';
    if (normalized.contains('انزو') ||
        normalized.contains('إنزو') ||
        normalized.contains('اسباب') ||
        normalized.contains('أسباب') ||
        normalized.contains('اختيار')) {
      return 'enzoReasons';
    }
    if (normalized.contains('المدرسة') ||
        normalized.contains('تعليم') ||
        normalized.contains('المادة')) {
      return 'schoolMaterial';
    }
    if (normalized.contains('سحب')) return 'withdrawalProof';
    if (normalized.contains('ريل') || normalized.contains('تفاعلي')) {
      return 'reels';
    }
    if (normalized.contains('تعاون')) return 'collaboration';
    if (normalized.contains('ترحيب') || normalized.contains('اثبات')) {
      return 'welcomeProof';
    }
    if (normalized.contains('طلبات') && normalized.contains('الشركة')) {
      return 'companyRequests';
    }
    return null;
  }

  factory PublishingTask.fromJson(Map<String, dynamic> json) {
    final platforms = json['allowed_platforms'];
    final companyRequestsRaw = json['company_requests'];
    return PublishingTask(
      id: _parseNullableInt(json['id']),
      name: json['name'] as String? ?? '',
      period: json['period'] as String? ?? 'month',
      requiredMonthly: _parseInt(json['required_monthly']),
      submittedCount: _parseInt(json['submitted_count']),
      remaining: _parseInt(json['remaining']),
      canSubmit: json['can_submit'] == true,
      allowedPlatforms: platforms is List
          ? platforms.map((e) => _parseInt(e)).toList()
          : const [],
      companyRequests: companyRequestsRaw is List
          ? companyRequestsRaw
              .whereType<Map<String, dynamic>>()
              .map(CompanyRequest.fromJson)
              .toList()
          : const [],
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    return _parseInt(value);
  }
}

class PublishingTasksException implements Exception {
  const PublishingTasksException(this.message);

  final String message;

  @override
  String toString() => message;
}
