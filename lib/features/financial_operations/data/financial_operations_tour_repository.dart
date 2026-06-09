import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../clients/models/clients_tour_content.dart';

class FinancialOperationsTourRepository {
  Future<ClientsTourContent> fetch() async {
    const arKey = 'FINANCIAL_OPERATIONS_AR';
    const enKey = 'FINANCIAL_OPERATIONS_EN';

    final response = await ApiClient.post(
      ApiConfig.tourNotesContentPath,
      body: {
        'keys': [arKey, enKey],
      },
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw ClientsTourException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true &&
        parsed['data'] is Map<String, dynamic>) {
      final key = LocaleController.instance.isArabic ? arKey : enKey;
      final data = parsed['data'] as Map<String, dynamic>;
      final selected = data[key];
      if (selected is Map<String, dynamic>) {
        return ClientsTourContent.fromJson(selected);
      }
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل الجولة التعريفية'
        : 'تعذر تحميل الجولة التعريفية';

    throw ClientsTourException(message);
  }
}
