import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/publishing_submission_item.dart';

class PublishingSubmissionsRepository {
  Future<void> addSubmission({
    required int taskId,
    required int platform,
    required String url,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.publishingSubmissionsAddPath,
      auth: true,
      body: {
        'agent_publishing_task_id': taskId,
        'platform': platform,
        'url': url.trim(),
      },
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw PublishingSubmissionException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر إرسال التقديم'
        : 'تعذر إرسال التقديم';

    throw PublishingSubmissionException(message);
  }

  Future<void> submitCompanyRequest({
    required int requestId,
    required String url,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.publishingSubmitCompanyRequestPath(requestId),
      auth: true,
      body: {'url': url.trim()},
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw PublishingSubmissionException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر إرسال طلب الشركة'
        : 'تعذر إرسال طلب الشركة';

    throw PublishingSubmissionException(message);
  }

  Future<List<PublishingSubmissionItem>> fetchMyHistory(int taskId) async {
    final response = await ApiClient.get(
      ApiConfig.publishingTaskMyHistoryPath(taskId),
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw PublishingSubmissionHistoryException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    List<dynamic>? items;
    if (body is List) {
      items = body;
    } else if (body is Map<String, dynamic>) {
      if (body['success'] == true && body['data'] is List) {
        items = body['data'] as List;
      } else if (body['data'] is List) {
        items = body['data'] as List;
      }
    }

    if (response.statusCode == 200 && items != null) {
      return items
          .whereType<Map<String, dynamic>>()
          .map(PublishingSubmissionItem.fromJson)
          .toList();
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل المشاركات'
        : 'تعذر تحميل المشاركات';

    throw PublishingSubmissionHistoryException(message);
  }
}

class PublishingSubmissionException implements Exception {
  const PublishingSubmissionException(this.message);

  final String message;

  @override
  String toString() => message;
}
