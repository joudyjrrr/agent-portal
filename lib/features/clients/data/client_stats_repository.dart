import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/client_stats.dart';

class ClientStatsRepository {
  Future<ClientStats> fetchMyClientsStats() async {
    final response = await ApiClient.get(
      ApiConfig.myClientsStatsPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw ClientStatsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return ClientStats.fromJson(body);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل إحصائيات العملاء'
        : 'تعذر تحميل إحصائيات العملاء';

    throw ClientStatsException(message);
  }
}
