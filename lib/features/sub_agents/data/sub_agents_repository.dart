import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/sub_agents_filters.dart';
import '../models/sub_agent_item.dart';

class SubAgentsRepository {
  Future<SubAgentsPage> fetchSubAgents({
    int page = 1,
    int perPage = 20,
    SubAgentsFilters filters = SubAgentsFilters.empty,
  }) async {
    final query = Uri(queryParameters: {
      'page': '$page',
      'forPage': '$perPage',
    }).query;

    final requestBody = filters.toApiBody();

    final response = await ApiClient.post(
      '${ApiConfig.getSubIbsPath}?$query',
      body: requestBody.isEmpty ? null : requestBody,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw SubAgentsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return SubAgentsPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل الوكلاء الفرعيين'
        : 'تعذر تحميل الوكلاء الفرعيين';

    throw SubAgentsException(message);
  }
}
