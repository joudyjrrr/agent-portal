import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/client_account_details.dart';

class ClientAccountRepository {
  Future<ClientAccountDetails> fetch(int clientId) async {
    final response = await ApiClient.get(
      ApiConfig.showAccountPath(clientId),
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw ClientAccountException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return ClientAccountDetails.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل بيانات العميل'
        : 'تعذر تحميل بيانات العميل';

    throw ClientAccountException(message);
  }
}
