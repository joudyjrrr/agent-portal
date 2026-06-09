import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';

class AgentRequestsRepository {
  Future<void> submitChangeToExclusive() async {
    final response = await ApiClient.get(
      ApiConfig.changeToExclusiveSubmitPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw AgentRequestException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر إرسال طلب التحويل'
        : 'تعذر إرسال طلب التحويل';

    throw AgentRequestException(message);
  }
}

class AgentRequestException implements Exception {
  const AgentRequestException(this.message);

  final String message;

  @override
  String toString() => message;
}
