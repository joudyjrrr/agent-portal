import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/session/app_session.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_session.dart';

class AuthRepository {
  Future<void> logout() async {
    AppSession.instance.clear();
    await TokenStorage.clear();
  }

  Future<AuthSession> login({
    required String email,
    required String password,
    required String fingerprint,
  }) async {
    late final http.Response response;

    try {
      response = await ApiClient.post(
        ApiConfig.loginPath,
        body: {
          'email': email.trim(),
          'password': password,
          'fingerprint': fingerprint,
        },
      );
    } on http.ClientException {
      throw const AuthException('تعذر الاتصال بالسيرفر، تحقق من الإنترنت');
    }

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw AuthException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true &&
        body['data'] is List &&
        (body['data'] as List).isNotEmpty) {
      final session = AuthSession.fromJson(
        (body['data'] as List).first as Map<String, dynamic>,
      );

      try {
        await TokenStorage.saveSession(session);
      } catch (_) {
        throw const AuthException(
          'تم تسجيل الدخول لكن فشل حفظ الجلسة. أوقف التطبيق وشغّله من جديد (flutter run)',
        );
      }

      return session;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'فشل تسجيل الدخول'
        : 'فشل تسجيل الدخول (${response.statusCode})';

    throw AuthException(message);
  }
}
