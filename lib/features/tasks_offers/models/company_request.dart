import 'publishing_submission_item.dart';

class CompanyRequest {
  const CompanyRequest({
    required this.id,
    required this.platform,
    required this.status,
    this.url,
    this.note,
    this.submittedAt,
    this.expiresAt,
  });

  final int id;
  final int platform;
  final int status;
  final String? url;
  final String? note;
  final DateTime? submittedAt;
  final DateTime? expiresAt;

  PublishingSubmissionStatus get submissionStatus =>
      PublishingSubmissionStatus.fromCode(status);

  bool get canSubmit => status == PublishingSubmissionStatus.pending.code;

  factory CompanyRequest.fromJson(Map<String, dynamic> json) {
    return CompanyRequest(
      id: _parseInt(json['id']),
      platform: _parseInt(json['platform']),
      status: _parseInt(json['status']),
      url: json['url'] as String?,
      note: json['note'] as String?,
      submittedAt: _parseDate(json['submitted_at']),
      expiresAt: _parseDate(json['expires_at']),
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
    return DateTime.tryParse(value.replaceFirst(' ', 'T'));
  }
}
