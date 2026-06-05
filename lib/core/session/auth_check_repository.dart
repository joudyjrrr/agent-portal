import 'dart:convert';

import '../config/api_config.dart';
import '../network/api_client.dart';
import 'auth_check.dart';

class AuthCheckRepository {
  Future<AuthCheck> fetch() async {
    final response = await ApiClient.get(
      ApiConfig.authCheckPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw AuthCheckException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return AuthCheck.fromJson(body);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر التحقق من الجلسة'
        : 'تعذر التحقق من الجلسة';

    throw AuthCheckException(message);
  }
}
