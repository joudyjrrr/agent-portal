import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../clients/models/clients_tour_content.dart';

enum TasksOffersTourKind {
  exclusive,
  normal,
  noRank,
}

class TasksOffersTourRepository {
  Future<ClientsTourContent> fetch({
    required TasksOffersTourKind kind,
    String rankName = '',
    String targetLots = '',
  }) async {
    final (arKey, enKey) = switch (kind) {
      TasksOffersTourKind.exclusive => (
          'SALARY_TASKS_EXCLUSIVE_AR',
          'SALARY_TASKS_EXCLUSIVE_EN',
        ),
      TasksOffersTourKind.normal => (
          'SALARY_TASKS_NORMAL_AR',
          'SALARY_TASKS_NORMAL_EN',
        ),
      TasksOffersTourKind.noRank => (
          'SALARY_TASKS_NO_RANK_AR',
          'SALARY_TASKS_NO_RANK_EN',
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
    required TasksOffersTourKind kind,
    required String rankName,
    required String targetLots,
  }) {
    final base = ClientsTourContent.fromJson(json);
    final steps = Map<String, ClientsTourStepContent>.from(base.steps);

    if (kind == TasksOffersTourKind.exclusive &&
        steps.containsKey('lotBonus')) {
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

    final tour = json['tour'];
    if (tour is Map<String, dynamic>) {
      final tourSteps = tour['steps'];
      if (tourSteps is Map<String, dynamic>) {
        final taskCards = tourSteps['taskCards'];
        if (taskCards is Map<String, dynamic>) {
          for (final entry in taskCards.entries) {
            if (entry.value is Map<String, dynamic>) {
              steps[entry.key] = ClientsTourStepContent.fromJson(
                entry.value as Map<String, dynamic>,
              );
            }
          }
        }
      }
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
