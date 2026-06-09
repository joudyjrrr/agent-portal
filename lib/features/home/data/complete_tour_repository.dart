import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';

class CompleteTourRepository {
  Future<void> complete() async {
    final response = await ApiClient.post(
      ApiConfig.completeTourPath,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw CompleteTourException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر إتمام الجولة التعريفية'
        : 'تعذر إتمام الجولة التعريفية';

    throw CompleteTourException(message);
  }
}

class CompleteTourException implements Exception {
  const CompleteTourException(this.message);

  final String message;

  @override
  String toString() => message;
}
