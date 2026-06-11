import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/daily_post_share.dart';

class DailyPostsRepository {
  Future<void> requestPost() async {
    final response = await ApiClient.get(
      ApiConfig.dailyPostRequestPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw DailyPostsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر طلب البوست اليومي'
        : 'تعذر طلب البوست اليومي';

    throw DailyPostsException(message);
  }

  Future<List<DailyPostShare>> fetchActiveShares() async {
    final response = await ApiClient.get(
      ApiConfig.dailyPostActiveSharesPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw DailyPostsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    List<dynamic>? items;
    if (body is List) {
      items = body;
    } else if (body is Map<String, dynamic> &&
        body['success'] == true &&
        body['data'] is List) {
      items = body['data'] as List;
    }

    if (response.statusCode == 200 && items != null) {
      return items
          .whereType<Map<String, dynamic>>()
          .map(DailyPostShare.fromJson)
          .toList();
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل المنشورات'
        : 'تعذر تحميل المنشورات';

    throw DailyPostsException(message);
  }

  Future<List<DailyPostShare>> fetchMyHistory() async {
    final response = await ApiClient.get(
      ApiConfig.dailyPostMyHistoryPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw DailyPostsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    List<dynamic>? items;
    if (body is List) {
      items = body;
    } else if (body is Map<String, dynamic> &&
        body['success'] == true &&
        body['data'] is List) {
      items = body['data'] as List;
    }

    if (response.statusCode == 200 && items != null) {
      return items
          .whereType<Map<String, dynamic>>()
          .map(DailyPostShare.fromJson)
          .toList();
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل المشاركات'
        : 'تعذر تحميل المشاركات';

    throw DailyPostsException(message);
  }

  Future<void> confirmShare({
    required int shareId,
    required String url,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.dailyPostSubmitSharePath(shareId),
      auth: true,
      body: {
        'url': url.trim(),
      },
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw DailyPostsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تأكيد المشاركة'
        : 'تعذر تأكيد المشاركة';

    throw DailyPostsException(message);
  }
}
