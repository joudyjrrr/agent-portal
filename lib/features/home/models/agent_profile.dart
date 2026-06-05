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
    final tradingAccount =
        json['tradingAccount'] as Map<String, dynamic>? ?? {};

    return AgentProfile(
      agencyName: json['agency_name'] as String? ?? '',
      agentName: json['agent_name'] as String? ?? '',
      agencyNumber: json['agency_number'] as int? ?? 0,
      agentRankId: json['agent_rank_id'] as int? ?? 0,
      dailyPublishingStatus: json['daily_publishing_status'] as int? ?? 0,
      referralUrl: json['referral_url'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      telegramChannelUrl: json['telegram_channel_url'] as String?,
      whatsapp: json['whatsapp'] as String?,
      youtubeUrl: json['youtube_url'] as String?,
      facebookUrl: json['facebook_url'] as String?,
      instagramUrl: json['instagram_url'] as String?,
      tiktokUrl: json['tiktok_url'] as String?,
      otherLinks: json['other_links'] as String?,
      agencyGroupUrl: json['agency_group_url'] as String?,
      email: tradingAccount['email'] as String? ?? '',
      balance: tradingAccount['balance'] as String? ?? '0.00',
    );
  }
}

class AgentException implements Exception {
  const AgentException(this.message);

  final String message;

  @override
  String toString() => message;
}
