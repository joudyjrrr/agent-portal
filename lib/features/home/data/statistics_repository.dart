import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/trading_statistics.dart';

class StatisticsRepository {
  Future<TradingStatistics> fetchStatistics() async {
    final response = await ApiClient.get(
      ApiConfig.tradingStatisticsPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw TradingStatisticsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return TradingStatistics.fromJson(body);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل الإحصائيات'
        : 'تعذر تحميل الإحصائيات';

    throw TradingStatisticsException(message);
  }
}
