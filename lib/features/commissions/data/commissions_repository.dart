import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/commission_item.dart';
import '../models/commissions_filters.dart';

class CommissionsRepository {
  Future<CommissionsPage> fetchCommissions({
    int page = 1,
    int perPage = 20,
    CommissionsFilters filters = CommissionsFilters.empty,
  }) async {
    final query = Uri(queryParameters: {
      'page': '$page',
      'forPage': '$perPage',
    }).query;

    final requestBody = filters.toApiBody();

    final response = await ApiClient.post(
      '${ApiConfig.mt5CommissionsPath}?$query',
      body: requestBody.isEmpty ? null : requestBody,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw CommissionsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return CommissionsPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل العمولات'
        : 'تعذر تحميل العمولات';

    throw CommissionsException(message);
  }
}
