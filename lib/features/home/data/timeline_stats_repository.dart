import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/timeline_stats.dart';

class TimelineStatsRepository {
  Future<TimelineStats> fetch({
    required DateTime from,
    required DateTime to,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.timelineStatsPath,
      body: {
        'from': _formatDate(from),
        'to': _formatDate(to),
      },
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw TimelineStatsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return TimelineStats.fromJson(body);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل الإحصائيات'
        : 'تعذر تحميل الإحصائيات';

    throw TimelineStatsException(message);
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
