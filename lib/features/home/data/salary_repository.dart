import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/agent_salary.dart';

class SalaryRepository {
  Future<AgentSalary> fetchSalary() async {
    final response = await ApiClient.get(
      ApiConfig.calculateSalaryPath,
      auth: true,
    );

    final dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw AgentSalaryException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        body is Map<String, dynamic> &&
        body['success'] == true) {
      return AgentSalary.fromJson(body);
    }

    final message = body is Map<String, dynamic>
        ? body['message'] as String? ?? 'تعذر تحميل بيانات الراتب'
        : 'تعذر تحميل بيانات الراتب';

    throw AgentSalaryException(message);
  }
}
