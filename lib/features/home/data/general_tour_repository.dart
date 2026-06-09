import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../clients/models/clients_tour_content.dart';
import '../models/general_tour_content.dart';

class GeneralTourRepository {
  Future<GeneralTourContentPackage> fetch({required int agentRankId}) async {
    final isArabic = LocaleController.instance.isArabic;
    final suffix = isArabic ? 'AR' : 'EN';
    final salaryTasksKey = _salaryTasksKey(agentRankId, suffix);

    final keys = [
      'GENERAL_HOME_$suffix',
      'GENERAL_CLIENTS_$suffix',
      'GENERAL_COMMISSIONS_$suffix',
      'GENERAL_STAGES_PATH_$suffix',
      'GENERAL_SUB_AGENTS_$suffix',
      'GENERAL_REFERRAL_TRANSFER_$suffix',
      'GENERAL_FINANCIAL_OPERATIONS_$suffix',
      salaryTasksKey,
      'GENERAL_PROMOTIONAL_BONUS_$suffix',
    ];

    final response = await ApiClient.post(
      ApiConfig.tourNotesContentPath,
      body: {'keys': keys},
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw GeneralTourException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode != 200 ||
        parsed is! Map<String, dynamic> ||
        parsed['success'] != true ||
        parsed['data'] is! Map<String, dynamic>) {
      final message = parsed is Map<String, dynamic>
          ? parsed['message'] as String? ?? 'تعذر تحميل الجولة التعريفية'
          : 'تعذر تحميل الجولة التعريفية';
      throw GeneralTourException(message);
    }

    final data = parsed['data'] as Map<String, dynamic>;
    final homeKey = 'GENERAL_HOME_$suffix';
    final homeJson = data[homeKey];
    if (homeJson is! Map<String, dynamic>) {
      throw const GeneralTourException('تعذر تحميل محتوى الجولة العامة');
    }

    final tour = homeJson['tour'];
    final hintJson = tour is Map<String, dynamic>
        ? tour['detailedExplanationHint']
        : null;

    return GeneralTourContentPackage(
      home: _parseTour(data, homeKey),
      clients: _parseTour(data, 'GENERAL_CLIENTS_$suffix'),
      commissions: _parseTour(data, 'GENERAL_COMMISSIONS_$suffix'),
      stagesPath: _parseTour(data, 'GENERAL_STAGES_PATH_$suffix'),
      subAgents: _parseTour(data, 'GENERAL_SUB_AGENTS_$suffix'),
      referralTransfer: _parseTour(data, 'GENERAL_REFERRAL_TRANSFER_$suffix'),
      financialOperations:
          _parseTour(data, 'GENERAL_FINANCIAL_OPERATIONS_$suffix'),
      salaryTasks: _parseTour(data, salaryTasksKey),
      promotionalBonus: _parseTour(data, 'GENERAL_PROMOTIONAL_BONUS_$suffix'),
      detailedHint: hintJson is Map<String, dynamic>
          ? GeneralTourDetailedHint.fromJson(hintJson)
          : const GeneralTourDetailedHint(
              label: '',
              prefix: '',
              suffix: '',
            ),
    );
  }

  ClientsTourContent _parseTour(
    Map<String, dynamic> data,
    String key,
  ) {
    final json = data[key];
    if (json is Map<String, dynamic>) {
      return ClientsTourContent.fromJson(json);
    }
    return const ClientsTourContent(steps: {});
  }

  String _salaryTasksKey(int agentRankId, String suffix) {
    if (agentRankId >= 2 && agentRankId <= 5) {
      return 'GENERAL_SALARY_TASKS_NORMAL_$suffix';
    }
    if (agentRankId == 6) {
      return 'GENERAL_SALARY_TASKS_NO_RANK_$suffix';
    }
    return 'GENERAL_SALARY_TASKS_EXCLUSIVE_$suffix';
  }
}
