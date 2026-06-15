import 'package:flutter/material.dart';

import '../../../core/locale/locale_controller.dart';

class StagePathRewardItem {
  const StagePathRewardItem({
    required this.icon,
    required this.labelAr,
    required this.labelEn,
    this.cashValue,
  });

  final IconData icon;
  final String labelAr;
  final String labelEn;
  /// Numeric cash amount without currency symbol, e.g. `200`, `1,000`.
  final String? cashValue;

  bool get isCash => cashValue != null;

  String get label =>
      LocaleController.instance.isArabic ? labelAr : labelEn;

  String get formattedCash {
    if (cashValue == null) return '';
    return LocaleController.instance.isArabic
        ? '${cashValue!}\$'
        : '\$${cashValue!}';
  }
}

class StagePathTierRewards {
  const StagePathTierRewards({this.items = const []});

  final List<StagePathRewardItem> items;

  bool get hasRewards => items.isNotEmpty;

  double get headerSlotWidth {
    if (items.length >= 3) return 112;
    if (items.length == 2) {
      return items.any((item) => item.isCash) ? 112 : 88;
    }
    if (items.length == 1 && items.first.isCash) return 86;
    return 64;
  }

  String? get compactBadgeLabel {
    if (items.isEmpty) return null;
    if (items.length == 1) return items.first.label;
    return LocaleController.instance.isArabic
        ? '${items.length} مكافآت'
        : '${items.length} rewards';
  }
}

abstract final class StagePathRewardsCatalog {
  static const _cash200 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '200\$ كاش',
    labelEn: '\$200 cash',
    cashValue: '200',
  );
  static const _cash500 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '500\$ كاش',
    labelEn: '\$500 cash',
    cashValue: '500',
  );
  static const _cash1000 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '1,000\$ كاش',
    labelEn: '\$1,000 cash',
    cashValue: '1,000',
  );
  static const _cash1500 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '1,500\$ كاش',
    labelEn: '\$1,500 cash',
    cashValue: '1,500',
  );
  static const _cash3000 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '3,000\$ كاش',
    labelEn: '\$3,000 cash',
    cashValue: '3,000',
  );
  static const _cash6000 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '6,000\$ كاش',
    labelEn: '\$6,000 cash',
    cashValue: '6,000',
  );
  static const _cash10000 = StagePathRewardItem(
    icon: Icons.payments_outlined,
    labelAr: '10,000\$ كاش',
    labelEn: '\$10,000 cash',
    cashValue: '10,000',
  );
  static const _privateTrip = StagePathRewardItem(
    icon: Icons.flight_rounded,
    labelAr: 'رحلة خاصة',
    labelEn: 'Private trip',
  );
  static const _car = StagePathRewardItem(
    icon: Icons.directions_car_outlined,
    labelAr: 'سيارة',
    labelEn: 'Car',
  );
  static const _cadillac = StagePathRewardItem(
    icon: Icons.directions_car_filled_outlined,
    labelAr: 'سيارة كاديلاك',
    labelEn: 'Cadillac',
  );
  static const _macbook = StagePathRewardItem(
    icon: Icons.laptop_mac_rounded,
    labelAr: 'ماك بوك',
    labelEn: 'MacBook',
  );
  static const _iphone = StagePathRewardItem(
    icon: Icons.smartphone_rounded,
    labelAr: 'آيفون',
    labelEn: 'iPhone',
  );
  static const _headphones = StagePathRewardItem(
    icon: Icons.headphones_rounded,
    labelAr: 'سماعة',
    labelEn: 'Headphones',
  );
  static const _watch = StagePathRewardItem(
    icon: Icons.watch_rounded,
    labelAr: 'ساعة',
    labelEn: 'Watch',
  );

  static const _kingBundle = [
    _car,
    _macbook,
    _iphone,
    _headphones,
    _watch,
  ];

  static const _legendBundle = [
    _cadillac,
    _macbook,
    _iphone,
    _headphones,
    _watch,
  ];

  static const Map<String, StagePathTierRewards> _byTierId = {
    'elite': StagePathTierRewards(items: [_cash200]),
    'bronze': StagePathTierRewards(items: [_cash200]),
    'silver': StagePathTierRewards(items: [_cash500]),
    'gold': StagePathTierRewards(items: [_cash1000]),
    'platinum': StagePathTierRewards(items: [_cash1500]),
    'diamond': StagePathTierRewards(items: [_cash3000]),
    'sapphire': StagePathTierRewards(items: [_privateTrip, _cash6000]),
    'emerald': StagePathTierRewards(items: [_cash10000]),
    'king': StagePathTierRewards(items: _kingBundle),
    'legend': StagePathTierRewards(items: _legendBundle),
  };

  static StagePathTierRewards forTierId(String tierId) {
    return _byTierId[tierId] ?? const StagePathTierRewards();
  }
}
