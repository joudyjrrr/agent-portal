import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/client_item.dart';
import '../models/clients_filters.dart';

class ClientsRepository {
  Future<ClientsPage> fetchClients({
    int page = 1,
    int perPage = 24,
    ClientsSortField orderBy = ClientsSortField.totalCommissions,
    String orderDir = 'desc',
    ClientsFilters filters = ClientsFilters.empty,
  }) async {
    final query = Uri(queryParameters: {
      'page': '$page',
      'forPage': '$perPage',
      'orderBy': orderBy.apiValue,
      'orderDir': orderDir,
    }).query;

    final requestBody = filters.toApiBody();

    final response = await ApiClient.post(
      '${ApiConfig.getClientsPath}?$query',
      body: requestBody.isEmpty ? null : requestBody,
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw ClientsException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return ClientsPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل العملاء'
        : 'تعذر تحميل العملاء';

    throw ClientsException(message);
  }
}
