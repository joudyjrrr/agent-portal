import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/models/auth_session.dart';

abstract final class TokenStorage {
  static const _tokenKey = 'auth_token';
  static const _expiresAtKey = 'auth_expires_at';
  static const _clientNameKey = 'auth_client_name';
  static const _accountNumberKey = 'auth_account_number';

  static Future<void> saveSession(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, session.token);
    await prefs.setString(_expiresAtKey, session.expiresAt);
    await prefs.setString(_clientNameKey, session.clientName);
    await prefs.setInt(_accountNumberKey, session.accountNumber);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<bool> hasValidToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return false;

    final expiresAt = prefs.getString(_expiresAtKey);
    if (expiresAt == null) return true;

    try {
      final expiry = DateTime.parse(expiresAt);
      if (DateTime.now().isAfter(expiry)) {
        await clear();
        return false;
      }
    } catch (_) {}

    return true;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_expiresAtKey);
    await prefs.remove(_clientNameKey);
    await prefs.remove(_accountNumberKey);
  }
}
