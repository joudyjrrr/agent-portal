import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/commission_lots_stats.dart';
import '../models/commission_statistics.dart';

class CommissionStatsRepository {
  Future<CommissionStatsPage> fetch({
    CommissionStatsTimeframe timeframe = CommissionStatsTimeframe.months,
    int page = 1,
  }) async {
    final query = Uri(queryParameters: {
      'timeframe': timeframe.apiValue,
      'page': '$page',
    }).query;

    final response = await ApiClient.post(
      '${ApiConfig.myCommissionsStatsPath}?$query',
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw CommissionStatsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return CommissionStatsPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل إحصائيات العمولات'
        : 'تعذر تحميل إحصائيات العمولات';

    throw CommissionStatsException(message);
  }

  Future<CommissionLotsStats> fetchLots() async {
    final response = await ApiClient.get(
      ApiConfig.myLotsStatsPath,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw CommissionStatsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return CommissionLotsStats.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل إحصائيات الأزواج والعملاء'
        : 'تعذر تحميل إحصائيات الأزواج والعملاء';

    throw CommissionStatsException(message);
  }
}
