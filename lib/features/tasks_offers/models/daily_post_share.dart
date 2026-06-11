class DailyPostShare {
  const DailyPostShare({
    required this.id,
    required this.requestDate,
    required this.requestedAt,
    required this.status,
    this.url,
    this.sharedAt,
  });

  final int id;
  final String requestDate;
  final String requestedAt;
  final int status;
  final String? url;
  final String? sharedAt;

  factory DailyPostShare.fromJson(Map<String, dynamic> json) {
    final requestedAt = json['requested_at'] as String? ?? '';
    final requestDate = json['request_date'] as String? ??
        (requestedAt.isNotEmpty ? requestedAt.split(' ').first : '');

    return DailyPostShare(
      id: _parseInt(json['id']),
      requestDate: requestDate,
      requestedAt: requestedAt,
      status: _parseInt(json['status']),
      url: json['url'] as String?,
      sharedAt: json['shared_at'] as String?,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String get displayRequestDate => _flipDate(requestDate);

  String get displayRequestedAt {
    if (requestedAt.isEmpty) return '-';
    final parts = requestedAt.split(' ');
    if (parts.length == 2) {
      return '${_flipDate(parts[0])} ${parts[1]}';
    }
    return requestedAt;
  }

  String get displaySharedAt {
    if (sharedAt == null || sharedAt!.isEmpty) return '-';
    final parts = sharedAt!.split(' ');
    if (parts.length == 2) {
      return '${_flipDate(parts[0])} ${parts[1]}';
    }
    return sharedAt!;
  }

  String? get displayUrl {
    final value = url?.trim();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  static String _flipDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return value;
    return '${parts[2]}-${parts[1]}-${parts[0]}';
  }
}

class DailyPostsException implements Exception {
  const DailyPostsException(this.message);

  final String message;

  @override
  String toString() => message;
}
