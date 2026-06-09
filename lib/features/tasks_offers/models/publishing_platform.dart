import 'package:flutter/material.dart';
import 'package:simple_icons/simple_icons.dart';

class PublishingPlatform {
  const PublishingPlatform({
    required this.id,
    required this.icon,
    required this.labelAr,
    required this.labelEn,
    required this.selectedTint,
  });

  final int id;
  final IconData icon;
  final String labelAr;
  final String labelEn;
  final Color selectedTint;

  String label(bool arabic) => arabic ? labelAr : labelEn;

  static const List<PublishingPlatform> all = [
    PublishingPlatform(
      id: 0,
      icon: SimpleIcons.telegram,
      labelAr: 'تيليجرام',
      labelEn: 'Telegram',
      selectedTint: Color(0xFF0E7490),
    ),
    PublishingPlatform(
      id: 1,
      icon: SimpleIcons.youtube,
      labelAr: 'يوتيوب',
      labelEn: 'YouTube',
      selectedTint: Color(0xFF7F1D1D),
    ),
    PublishingPlatform(
      id: 2,
      icon: SimpleIcons.instagram,
      labelAr: 'انستغرام',
      labelEn: 'Instagram',
      selectedTint: Color(0xFF831843),
    ),
    PublishingPlatform(
      id: 3,
      icon: SimpleIcons.tiktok,
      labelAr: 'تيك توك',
      labelEn: 'TikTok',
      selectedTint: Color(0xFF134E4A),
    ),
    PublishingPlatform(
      id: 4,
      icon: SimpleIcons.facebook,
      labelAr: 'فيسبوك',
      labelEn: 'Facebook',
      selectedTint: Color(0xFF1E3A8A),
    ),
    PublishingPlatform(
      id: 5,
      icon: SimpleIcons.threads,
      labelAr: 'ثريدز',
      labelEn: 'Threads',
      selectedTint: Color(0xFF374151),
    ),
    PublishingPlatform(
      id: 6,
      icon: SimpleIcons.x,
      labelAr: 'X',
      labelEn: 'X',
      selectedTint: Color(0xFF111827),
    ),
    PublishingPlatform(
      id: 7,
      icon: Icons.business_center_outlined,
      labelAr: 'لينكدإن',
      labelEn: 'LinkedIn',
      selectedTint: Color(0xFF1E3A8A),
    ),
    PublishingPlatform(
      id: 8,
      icon: SimpleIcons.whatsapp,
      labelAr: 'واتساب',
      labelEn: 'WhatsApp',
      selectedTint: Color(0xFF14532D),
    ),
  ];

  static PublishingPlatform? forId(int id) {
    for (final platform in all) {
      if (platform.id == id) return platform;
    }
    return null;
  }

  static IconData iconFor(int id) {
    return forId(id)?.icon ?? Icons.public_rounded;
  }

  static String labelFor(int id, bool arabic) {
    return forId(id)?.label(arabic) ??
        (arabic ? 'منصة' : 'Platform');
  }
}

bool isValidPublishingUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;

  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme) return false;
  if (uri.scheme != 'http' && uri.scheme != 'https') return false;
  return uri.host.isNotEmpty;
}
