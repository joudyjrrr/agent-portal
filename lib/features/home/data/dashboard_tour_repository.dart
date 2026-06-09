import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../clients/models/clients_tour_content.dart';

enum DashboardTourKind {
  exclusive,
  normal,
}

class DashboardTourRepository {
  Future<ClientsTourContent> fetch({
    required DashboardTourKind kind,
    String rankName = '',
    String targetLots = '',
  }) async {
    final (arKey, enKey) = switch (kind) {
      DashboardTourKind.exclusive => (
          'DASHBOARD_EXCLUSIVE_AR',
          'DASHBOARD_EXCLUSIVE_EN',
        ),
      DashboardTourKind.normal => (
          'DASHBOARD_NORMAL_AR',
          'DASHBOARD_NORMAL_EN',
        ),
    };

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
        return _parseContent(
          selected,
          kind: kind,
          rankName: rankName,
          targetLots: targetLots,
        );
      }
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل الجولة التعريفية'
        : 'تعذر تحميل الجولة التعريفية';

    throw ClientsTourException(message);
  }

  ClientsTourContent _parseContent(
    Map<String, dynamic> json, {
    required DashboardTourKind kind,
    required String rankName,
    required String targetLots,
  }) {
    final base = ClientsTourContent.fromJson(json);
    final steps = Map<String, ClientsTourStepContent>.from(base.steps);

    if (kind == DashboardTourKind.exclusive && steps.containsKey('lotBonus')) {
      final step = steps['lotBonus']!;
      steps['lotBonus'] = ClientsTourStepContent(
        title: step.title,
        description: _applyPlaceholders(
          step.description,
          rankName: rankName,
          targetLots: targetLots,
        ),
      );
    }

    return ClientsTourContent(steps: steps);
  }

  String _applyPlaceholders(
    String text, {
    required String rankName,
    required String targetLots,
  }) {
    return text
        .replaceAll('{{rankName}}', rankName)
        .replaceAll('{{targetLots}}', targetLots);
  }
}
