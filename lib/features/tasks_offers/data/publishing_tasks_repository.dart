import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/publishing_task.dart';

class PublishingTasksRepository {
  Future<List<PublishingTask>> fetchTasks() async {
    final response = await ApiClient.get(
      ApiConfig.publishingTasksProgressPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw PublishingTasksException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true &&
        body['data'] is List) {
      final items = <PublishingTask>[];
      for (final item in body['data'] as List) {
        if (item is Map<String, dynamic>) {
          items.add(PublishingTask.fromJson(item));
        }
      }
      return items..sort(PublishingTask.compareForDisplay);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل المهام'
        : 'تعذر تحميل المهام';

    throw PublishingTasksException(message);
  }
}
