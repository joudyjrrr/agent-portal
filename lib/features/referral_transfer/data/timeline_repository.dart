import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/timeline_filters.dart';
import '../models/timeline_item.dart';

class TimelineRepository {
  Future<TimelinePage> fetchTimeline({
    int page = 1,
    int perPage = 24,
    TimelineFilters filters = TimelineFilters.empty,
  }) async {
    final query = Uri(queryParameters: {
      'page': '$page',
      'forPage': '$perPage',
    }).query;

    final requestBody = filters.toApiBody();

    final response = await ApiClient.post(
      '${ApiConfig.myTimelinePath}?$query',
      body: requestBody,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw TimelineException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return TimelinePage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل سجل الإحالة والتحويل'
        : 'تعذر تحميل سجل الإحالة والتحويل';

    throw TimelineException(message);
  }
}
