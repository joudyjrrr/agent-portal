import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../storage/token_storage.dart';
import 'api_logger.dart';

abstract final class ApiClient {
  static const Duration _timeout = Duration(seconds: 30);

  static Future<http.Response> get(
    String path, {
    bool auth = true,
  }) {
    return _request('GET', path, auth: auth);
  }

  static Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) {
    return _request('POST', path, body: body, auth: auth);
  }

  static Future<http.Response> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) {
    return _request('PUT', path, body: body, auth: auth);
  }

  static Future<http.Response> delete(
    String path, {
    bool auth = true,
  }) {
    return _request('DELETE', path, auth: auth);
  }

  static Future<http.Response> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (auth) {
      final token = await TokenStorage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final encodedBody = body == null ? null : jsonEncode(body);
    final startedAt = DateTime.now();

    ApiLogger.request(
      method: method,
      url: uri.toString(),
      headers: headers,
      body: body,
    );

    try {
      final response = await switch (method) {
        'GET' => http.get(uri, headers: headers).timeout(_timeout),
        'POST' => http
            .post(uri, headers: headers, body: encodedBody)
            .timeout(_timeout),
        'PUT' => http
            .put(uri, headers: headers, body: encodedBody)
            .timeout(_timeout),
        'DELETE' => http.delete(uri, headers: headers).timeout(_timeout),
        _ => throw UnsupportedError('Unsupported HTTP method: $method'),
      };

      ApiLogger.response(
        method: method,
        url: uri.toString(),
        statusCode: response.statusCode,
        body: response.body,
        duration: DateTime.now().difference(startedAt),
      );

      return response;
    } catch (error) {
      ApiLogger.error(
        method: method,
        url: uri.toString(),
        error: error,
        duration: DateTime.now().difference(startedAt),
      );
      rethrow;
    }
  }
}
