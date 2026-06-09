import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../models/general_invite_content.dart';

class GeneralInviteRepository {
  Future<GeneralInviteContent> fetch() async {
    const arKey = 'GENERAL_INVITE_AR';
    const enKey = 'GENERAL_INVITE_EN';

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
      throw GeneralInviteException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true &&
        parsed['data'] is Map<String, dynamic>) {
      final data = parsed['data'] as Map<String, dynamic>;
      final key = LocaleController.instance.isArabic ? arKey : enKey;
      final selected = data[key];
      if (selected is Map<String, dynamic>) {
        final invite = selected['invite'];
        if (invite is Map<String, dynamic>) {
          return GeneralInviteContent.fromJson(invite);
        }
      }

      final fallbackInvite = data['invite'];
      if (fallbackInvite is Map<String, dynamic>) {
        return GeneralInviteContent.fromJson(fallbackInvite);
      }
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل رسالة الجولة'
        : 'تعذر تحميل رسالة الجولة';

    throw GeneralInviteException(message);
  }
}
