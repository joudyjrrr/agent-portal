import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/financial_transaction.dart';
import '../models/financial_transactions_filters.dart';

class FinancialTransactionsRepository {
  Future<FinancialTransactionsPage> fetchHistory({
    int page = 1,
    int perPage = 20,
    FinancialTransactionsFilters filters = FinancialTransactionsFilters.empty,
  }) async {
    final query = Uri(queryParameters: {
      'page': '$page',
      'forPage': '$perPage',
    }).query;

    final body = filters.toApiBody();

    final response = await ApiClient.post(
      '${ApiConfig.transactionsHistoryPath}?$query',
      body: body.isEmpty ? null : body,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw FinancialTransactionsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return FinancialTransactionsPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل العمليات المالية'
        : 'تعذر تحميل العمليات المالية';

    throw FinancialTransactionsException(message);
  }
}
