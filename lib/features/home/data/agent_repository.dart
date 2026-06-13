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
        body['success'] == true) {
      final agent = _readAgentPayload(body);
      if (agent != null) {
        return AgentProfile.fromJson(agent);
      }
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل بيانات الحساب'
        : 'تعذر تحميل بيانات الحساب';

    throw AgentException(message);
  }

  static Map<String, dynamic>? _readAgentPayload(Map<String, dynamic> body) {
    final rawAgent = body['agent'] ?? body['data'];
    if (rawAgent is! Map) return null;

    final agent = rawAgent is Map<String, dynamic>
        ? Map<String, dynamic>.from(rawAgent)
        : Map<String, dynamic>.from(rawAgent);

    for (final key in ['tradingAccount', 'trading_account']) {
      if (agent[key] != null) continue;
      if (body[key] != null) {
        agent[key] = body[key];
      }
    }

    return agent;
  }
}
