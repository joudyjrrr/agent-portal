import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/salary_statistics.dart';

class SalaryStatisticsRepository {
  Future<SalaryStatistics> fetch() async {
    final response = await ApiClient.get(
      ApiConfig.mySalariesStatsPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw SalaryStatisticsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return SalaryStatistics.fromJson(body);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل إحصائيات الرواتب'
        : 'تعذر تحميل إحصائيات الرواتب';

    throw SalaryStatisticsException(message);
  }
}

class SalaryStatisticsException implements Exception {
  const SalaryStatisticsException(this.message);

  final String message;

  @override
  String toString() => message;
}
