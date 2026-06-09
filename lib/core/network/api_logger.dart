import 'dart:convert';

import 'package:flutter/foundation.dart';

abstract final class ApiLogger {
  static void request({
    required String method,
    required String url,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      _box(
        title: 'REQUEST  $method',
        lines: [
          'URL: $url',
          if (headers != null && headers.isNotEmpty)
            'Headers:\n${_formatMap(_sanitizeHeaders(headers))}',
          if (body != null) 'Body:\n${_formatBody(body)}',
        ],
      ),
    );
  }

  static void response({
    required String method,
    required String url,
    required int statusCode,
    required String body,
    required Duration duration,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      _box(
        title: 'RESPONSE $method  [$statusCode]  (${duration.inMilliseconds}ms)',
        lines: [
          'URL: $url',
          'Body:\n${_formatBody(body)}',
        ],
      ),
    );
  }

  static void error({
    required String method,
    required String url,
    required Object error,
    Duration? duration,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      _box(
        title: 'API ERROR  $method',
        lines: [
          'URL: $url',
          if (duration != null) 'Duration: ${duration.inMilliseconds}ms',
          'Error: $error',
        ],
      ),
    );
  }

  static Map<String, String> _sanitizeHeaders(Map<String, String> headers) {
    final sanitized = Map<String, String>.from(headers);
    final auth = sanitized['Authorization'];
    if (auth != null && auth.startsWith('Bearer ')) {
      sanitized['Authorization'] = 'Bearer ***';
    }
    return sanitized;
  }

  static Object _sanitizeBodyObject(Object body) {
    if (body is Map<String, dynamic>) {
      final sanitized = Map<String, dynamic>.from(body);
      for (final key in ['password', 'token', 'fingerprint']) {
        if (sanitized.containsKey(key)) {
          sanitized[key] = '***';
        }
      }
      return sanitized;
    }
    return body;
  }

  static String _formatBody(Object body) {
    if (body is String) {
      try {
        final decoded = jsonDecode(body);
        return const JsonEncoder.withIndent('  ').convert(decoded);
      } catch (_) {
        return body;
      }
    }

    return const JsonEncoder.withIndent('  ').convert(_sanitizeBodyObject(body));
  }

  static String _formatMap(Map<String, String> map) {
    return map.entries.map((e) => '  ${e.key}: ${e.value}').join('\n');
  }

  static String _box({required String title, required List<String> lines}) {
    final content = lines.join('\n');
    final divider = '─' * 48;
    return '\n$divider\n$title\n$divider\n$content\n$divider';
  }
}
