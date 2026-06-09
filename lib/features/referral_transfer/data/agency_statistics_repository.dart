import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/agency_statistics.dart';

class AgencyStatisticsRepository {
  Future<AgencyStatistics> fetch({
    required DateTime from,
    required DateTime to,
  }) async {
    final query = Uri(queryParameters: {
      'from': _formatFrom(from),
      'to': _formatTo(to),
    }).query;

    final response = await ApiClient.post(
      '${ApiConfig.myAgencyStatisticsPath}?$query',
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw AgencyStatisticsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return AgencyStatistics.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ??
            'تعذر تحميل إحصائيات الوكالة'
        : 'تعذر تحميل إحصائيات الوكالة';

    throw AgencyStatisticsException(message);
  }

  String _formatFrom(DateTime date) {
    return '${_datePart(date)} 00:00:00';
  }

  String _formatTo(DateTime date) {
    return '${_datePart(date)} 23:59:59';
  }

  String _datePart(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
