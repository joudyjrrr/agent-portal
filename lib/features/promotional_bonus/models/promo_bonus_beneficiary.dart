import '../../../core/locale/locale_controller.dart';
import '../../../core/utils/date_labels.dart';

class PromoBonusBeneficiary {
  const PromoBonusBeneficiary({
    required this.id,
    required this.name,
    required this.email,
    required this.country,
    required this.batchId,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String country;
  final int batchId;
  final DateTime createdAt;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get displayCreatedAt {
    final local = createdAt.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final month = DateLabels.shortMonth(local.month);
    if (LocaleController.instance.isArabic) {
      return '${local.day} $month ${local.year}، $hour:$minute';
    }
    return '${local.day} $month ${local.year}, $hour:$minute';
  }

  factory PromoBonusBeneficiary.fromJson(Map<String, dynamic> json) {
    return PromoBonusBeneficiary(
      id: _parseInt(json['id']),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      country: json['country'] as String? ?? '',
      batchId: _parseInt(json['batch_id']),
      createdAt: _parseDate(json['created_at']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ??
          DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}

class PromoBonusBeneficiariesPage {
  const PromoBonusBeneficiariesPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  final List<PromoBonusBeneficiary> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  factory PromoBonusBeneficiariesPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final itemsJson = data['data'];
    final items = <PromoBonusBeneficiary>[];
    if (itemsJson is List) {
      for (final item in itemsJson) {
        if (item is Map<String, dynamic>) {
          items.add(PromoBonusBeneficiary.fromJson(item));
        }
      }
    }

    return PromoBonusBeneficiariesPage(
      items: items,
      currentPage: _parseInt(data['current_page']),
      lastPage: _parseInt(data['last_page']),
      total: _parseInt(data['total']),
      perPage: _parseInt(data['per_page']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
