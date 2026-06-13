class AgentProfile {
  const AgentProfile({
    required this.agencyName,
    required this.agentName,
    required this.agencyNumber,
    required this.agentRankId,
    required this.dailyPublishingStatus,
    required this.referralUrl,
    required this.createdAt,
    required this.telegramChannelUrl,
    required this.whatsapp,
    required this.youtubeUrl,
    required this.facebookUrl,
    required this.instagramUrl,
    required this.tiktokUrl,
    required this.otherLinks,
    required this.agencyGroupUrl,
    required this.email,
    required this.balance,
  });

  final String agencyName;
  final String agentName;
  final int agencyNumber;
  final int agentRankId;
  final int dailyPublishingStatus;
  final String referralUrl;
  final String createdAt;
  final String? telegramChannelUrl;
  final String? whatsapp;
  final String? youtubeUrl;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? tiktokUrl;
  final String? otherLinks;
  final String? agencyGroupUrl;
  final String email;
  final String balance;

  bool get isActive => dailyPublishingStatus == 1;

  String get displayName => agencyName.isNotEmpty ? agencyName : agentName;

  String get initials {
    final words = displayName.trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return '';
    if (words.length == 1) return words.first.substring(0, 1);
    return words.first.substring(0, 1) + words[1].substring(0, 1);
  }

  String get rankLabel {
    return switch (agentRankId) {
      9 => 'Gold',
      8 => 'Silver',
      7 => 'Bronze',
      _ => 'Agent',
    };
  }

  factory AgentProfile.fromJson(Map<String, dynamic> json) {
    final tradingAccount = _readTradingAccount(json);

    return AgentProfile(
      agencyName: json['agency_name'] as String? ?? '',
      agentName: json['agent_name'] as String? ?? '',
      agencyNumber: _parseInt(json['agency_number']) != 0
          ? _parseInt(json['agency_number'])
          : _parseInt(tradingAccount['login']),
      agentRankId: _parseInt(json['agent_rank_id']),
      dailyPublishingStatus: _parseInt(json['daily_publishing_status']),
      referralUrl: json['referral_url'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      telegramChannelUrl: _readString(json['telegram_channel_url']),
      whatsapp: _readString(json['whatsapp']),
      youtubeUrl: _readString(json['youtube_url']),
      facebookUrl: _readString(json['facebook_url']),
      instagramUrl: _readString(json['instagram_url']),
      tiktokUrl: _readString(json['tiktok_url']),
      otherLinks: _readString(json['other_links']),
      agencyGroupUrl: _readString(json['agency_group_url']),
      email: _readString(tradingAccount['email']) ??
          _readString(json['email']) ??
          '',
      balance: _formatBalance(tradingAccount['balance']),
    );
  }

  static Map<String, dynamic> _readTradingAccount(Map<String, dynamic> json) {
    for (final key in ['tradingAccount', 'trading_account']) {
      final raw = json[key];
      if (raw is Map<String, dynamic>) {
        return Map<String, dynamic>.from(raw);
      }
      if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }
    }
    return const {};
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _formatBalance(dynamic value) {
    if (value == null) return '0.00';
    if (value is String) return value;
    if (value is num) return value.toStringAsFixed(2);
    return '0.00';
  }
}

class AgentException implements Exception {
  const AgentException(this.message);

  final String message;

  @override
  String toString() => message;
}
