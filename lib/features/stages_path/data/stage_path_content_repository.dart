import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../models/stage_path_models.dart';

class StagePathContentRepository {
  Future<List<List<StagePathSection>>> fetchTierSections() async {
    const arKey = 'STAGE_PATH_PAGE_AR';
    const enKey = 'STAGE_PATH_PAGE_EN';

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
      throw StagePathException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode != 200 ||
        parsed is! Map<String, dynamic> ||
        parsed['success'] != true ||
        parsed['data'] is! Map<String, dynamic>) {
      final message = parsed is Map<String, dynamic>
          ? parsed['message'] as String? ?? 'تعذر تحميل مسار المراحل'
          : 'تعذر تحميل مسار المراحل';
      throw StagePathException(message);
    }

    final key = LocaleController.instance.isArabic ? arKey : enKey;
    final data = parsed['data'] as Map<String, dynamic>;
    final raw = data[key];
    if (raw is! List<dynamic>) {
      throw const StagePathException('تعذر تحميل محتوى مسار المراحل');
    }

    return raw.map((tierSections) {
      if (tierSections is! List<dynamic>) return const <StagePathSection>[];
      return tierSections
          .whereType<Map<String, dynamic>>()
          .map(StagePathSection.fromJson)
          .toList();
    }).toList();
  }
}
