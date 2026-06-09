enum PublishingSubmissionStatus {
  pending(0),
  submitted(1),
  verified(2),
  rejected(3);

  const PublishingSubmissionStatus(this.code);

  final int code;

  static PublishingSubmissionStatus fromCode(int code) {
    return PublishingSubmissionStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => PublishingSubmissionStatus.pending,
    );
  }
}

class PublishingSubmissionItem {
  const PublishingSubmissionItem({
    required this.id,
    required this.platform,
    required this.url,
    required this.status,
    required this.submittedAt,
  });

  final int id;
  final int platform;
  final String url;
  final PublishingSubmissionStatus status;
  final DateTime? submittedAt;

  factory PublishingSubmissionItem.fromJson(Map<String, dynamic> json) {
    return PublishingSubmissionItem(
      id: _parseInt(json['id']),
      platform: _parseInt(json['platform']),
      url: json['url'] as String? ?? '',
      status: PublishingSubmissionStatus.fromCode(_parseInt(json['status'])),
      submittedAt: _parseDate(json['submitted_at']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}

class PublishingSubmissionHistoryException implements Exception {
  const PublishingSubmissionHistoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
