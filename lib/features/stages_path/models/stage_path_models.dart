class StagePathSection {
  const StagePathSection({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  factory StagePathSection.fromJson(Map<String, dynamic> json) {
    return StagePathSection(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class StagePathTierItem {
  const StagePathTierItem({
    required this.tierId,
    required this.tierRankId,
    required this.tierName,
    required this.programLabel,
    required this.isExclusive,
    required this.state,
    required this.sections,
    this.requirementsPreview,
    this.progressItems = const [],
    this.nextRankName,
    this.arrivalGiftAmount,
    this.showExclusiveBannerBefore = false,
  });

  final String tierId;
  final int tierRankId;
  final String tierName;
  final String programLabel;
  final bool isExclusive;
  final StagePathTierState state;
  final List<StagePathSection> sections;
  final String? requirementsPreview;
  final List<StagePathProgressItem> progressItems;
  final String? nextRankName;
  final String? arrivalGiftAmount;
  final bool showExclusiveBannerBefore;
}

class StagePathProgressItem {
  const StagePathProgressItem({
    required this.label,
    required this.current,
    required this.target,
    required this.icon,
  });

  final String label;
  final int current;
  final int target;
  final StagePathProgressIcon icon;

  double get progress =>
      target == 0 ? 0 : (current / target).clamp(0, 1).toDouble();

  String get percentText => '${(progress * 100).round()}%';
}

enum StagePathTierState { completed, current, next, upcoming, locked }

enum StagePathProgressIcon { clients, funded }

class StagePathPageData {
  const StagePathPageData({
    required this.currentRankId,
    required this.items,
  });

  final int currentRankId;
  final List<StagePathTierItem> items;
}

class StagePathException implements Exception {
  const StagePathException(this.message);

  final String message;

  @override
  String toString() => message;
}
