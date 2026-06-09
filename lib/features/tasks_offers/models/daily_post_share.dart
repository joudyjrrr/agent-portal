class DailyPostShare {
  const DailyPostShare({
    required this.id,
    required this.requestDate,
    required this.requestedAt,
    required this.status,
    this.url,
  });

  final int id;
  final String requestDate;
  final String requestedAt;
  final int status;
  final String? url;

  factory DailyPostShare.fromJson(Map<String, dynamic> json) {
    return DailyPostShare(
      id: _parseInt(json['id']),
      requestDate: json['request_date'] as String? ?? '',
      requestedAt: json['requested_at'] as String? ?? '',
      status: _parseInt(json['status']),
      url: json['url'] as String?,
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
