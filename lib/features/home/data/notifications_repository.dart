import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/agent_notification.dart';

class NotificationsRepository {
  Future<int> fetchUnreadCount() async {
    final response = await ApiClient.get(
      ApiConfig.notificationsUnreadCountPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      return 0;
    }

    if (response.statusCode != 200 || body is! Map<String, dynamic>) {
      return 0;
    }

    final data = body['data'];
    if (data is Map<String, dynamic> && data['count'] != null) {
      return _parseCount(data['count']);
    }

    return _parseCount(body['count']);
  }

  Future<List<AgentNotification>> fetchNotifications({int page = 1}) async {
    final response = await ApiClient.get(
      '${ApiConfig.notificationsPath}?page=$page',
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw NotificationsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode != 200 || body is! Map<String, dynamic>) {
      throw const NotificationsException('تعذر تحميل الإشعارات');
    }

    final items = body['data'];
    if (items is! List) {
      throw const NotificationsException('تعذر تحميل الإشعارات');
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(AgentNotification.fromJson)
        .toList();
  }

  int _parseCount(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class NotificationsException implements Exception {
  const NotificationsException(this.message);

  final String message;

  @override
  String toString() => message;
}
