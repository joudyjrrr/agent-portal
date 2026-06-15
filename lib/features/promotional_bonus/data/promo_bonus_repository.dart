import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/promo_bonus_batch.dart';
import '../models/promo_bonus_beneficiary.dart';
import '../models/promo_bonus_cycle.dart';

class PromoBonusRepository {
  Future<PromoBonusCyclesPage> fetchCycles({
    int page = 1,
    int perPage = 24,
    int? status,
    DateTime? from,
    DateTime? to,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'forPage': '$perPage',
    };
    if (status != null) {
      params['status'] = '$status';
    }
    if (from != null) {
      params['from'] = _formatFrom(from);
    }
    if (to != null) {
      params['to'] = _formatTo(to);
    }
    final query = Uri(queryParameters: params).query;

    final response = await ApiClient.post(
      '${ApiConfig.promoBonusMyCyclesPath}?$query',
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return PromoBonusCyclesPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل البونص الترويجي'
        : 'تعذر تحميل البونص الترويجي';

    throw PromoBonusException(message);
  }

  String _formatFrom(DateTime date) {
    return '${_datePart(date)} 00:00:00';
  }

  String _formatTo(DateTime date) {
    return '${_datePart(date)} 23:59:59';
  }

  String _datePart(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<PromoBonusCycle?> editCycle({
    required int id,
    required String title,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.promoBonusEditCyclePath(id),
      body: {'title': title.trim()},
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      final data = parsed['data'];
      if (data is Map<String, dynamic>) {
        return PromoBonusCycle.fromJson(data);
      }
      return null;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تعديل اسم الدورة'
        : 'تعذر تعديل اسم الدورة';

    throw PromoBonusException(message);
  }

  Future<List<PromoBonusBatch>> fetchBatches({required int cycleId}) async {
    final response = await ApiClient.get(
      ApiConfig.promoBonusCycleBatchesPath(cycleId),
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      final data = parsed['data'];
      if (data is! List) return const [];

      final batches = <PromoBonusBatch>[
        for (final item in data)
          if (item is Map<String, dynamic>)
            PromoBonusBatch.fromJson(item),
      ];
      batches.sort((a, b) {
        final byStatus = a.status.compareTo(b.status);
        if (byStatus != 0) return byStatus;
        return b.batchNumber.compareTo(a.batchNumber);
      });
      return batches;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل الدفعات'
        : 'تعذر تحميل الدفعات';

    throw PromoBonusException(message);
  }

  Future<void> addBatch({
    required int cycleId,
    required DateTime startAt,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.promoBonusAddBatchPath,
      body: {
        'cycle_id': cycleId,
        'start_at': _formatStartAt(startAt),
      },
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر إضافة الدفعة'
        : 'تعذر إضافة الدفعة';

    throw PromoBonusException(message);
  }

  String _formatStartAt(DateTime dateTime) {
    final utc = dateTime.toUtc();
    final year = utc.year.toString().padLeft(4, '0');
    final month = utc.month.toString().padLeft(2, '0');
    final day = utc.day.toString().padLeft(2, '0');
    final hour = utc.hour.toString().padLeft(2, '0');
    final minute = utc.minute.toString().padLeft(2, '0');
    final second = utc.second.toString().padLeft(2, '0');
    return '$year-$month-${day}T$hour:$minute:${second}Z';
  }

  Future<PromoBonusBeneficiariesPage> fetchBeneficiaries({
    required int batchId,
    int page = 1,
  }) async {
    final query = Uri(queryParameters: {'page': '$page'}).query;
    final response = await ApiClient.get(
      '${ApiConfig.promoBonusGetBeneficiariesPath(batchId)}?$query',
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return PromoBonusBeneficiariesPage.fromJson(parsed);
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر تحميل المستفيدين'
        : 'تعذر تحميل المستفيدين';

    throw PromoBonusException(message);
  }

  Future<void> addBeneficiary({
    required int batchId,
    required String name,
    required String email,
    required String country,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.promoBonusAddBeneficiaryPath(batchId),
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'country': country,
      },
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر إضافة المستفيد'
        : 'تعذر إضافة المستفيد';

    throw PromoBonusException(message);
  }

  Future<void> deleteBeneficiary({required int beneficiaryId}) async {
    final response = await ApiClient.get(
      ApiConfig.promoBonusDeleteBeneficiaryPath(beneficiaryId),
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر حذف المستفيد'
        : 'تعذر حذف المستفيد';

    throw PromoBonusException(message);
  }

  Future<void> startBatch({
    required int batchId,
    required String meetUrl,
  }) async {
    final response = await ApiClient.post(
      ApiConfig.promoBonusStartBatchPath(batchId),
      body: {'meet_url': meetUrl.trim()},
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر بدء الدفعة'
        : 'تعذر بدء الدفعة';

    throw PromoBonusException(message);
  }

  Future<void> completeBatch({required int batchId}) async {
    final response = await ApiClient.get(
      ApiConfig.promoBonusCompleteBatchPath(batchId),
      auth: true,
    );

    final dynamic parsed;
    try {
      parsed = jsonDecode(response.body);
    } catch (_) {
      throw PromoBonusException(
        'استجابة غير صالحة من السيرفر (${response.statusCode})',
      );
    }

    if (response.statusCode == 200 &&
        parsed is Map<String, dynamic> &&
        parsed['success'] == true) {
      return;
    }

    final message = parsed is Map<String, dynamic>
        ? parsed['message'] as String? ?? 'تعذر إكمال الدفعة'
        : 'تعذر إكمال الدفعة';

    throw PromoBonusException(message);
  }
}
