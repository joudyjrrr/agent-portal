import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/agent_profile.dart';

class AgentRepository {
  Future<AgentProfile> fetchMe() async {
    final response = await ApiClient.post(
      ApiConfig.agentMePath,
      body: {},
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw AgentException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true &&
        body['agent'] is Map<String, dynamic>) {
      return AgentProfile.fromJson(body['agent'] as Map<String, dynamic>);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل بيانات الحساب'
        : 'تعذر تحميل بيانات الحساب';

    throw AgentException(message);
  }
}
