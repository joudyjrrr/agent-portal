import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';

enum AgentNotificationType {
  exclusiveRejected,
  exclusiveAccepted,
  unknown,
}

class AgentNotification {
  const AgentNotification({
    required this.id,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.payload,
  });

  final String id;
  final AgentNotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? payload;

  factory AgentNotification.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    Map<String, dynamic>? payload;
    if (rawData is Map<String, dynamic>) {
      payload = rawData;
    }

    return AgentNotification(
      id: json['id'] as String? ?? '',
      type: _parseType(json['type'] as String?),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      payload: payload,
    );
  }

  static AgentNotificationType _parseType(String? value) {
    return switch (value) {
      'AgentExclusiveAgencyRejectedNotification' =>
        AgentNotificationType.exclusiveRejected,
      'AgentExclusiveAgencyAcceptedNotification' =>
        AgentNotificationType.exclusiveAccepted,
      _ => AgentNotificationType.unknown,
    };
  }

  String get tagLabel => switch (type) {
        AgentNotificationType.exclusiveRejected =>
          AppStrings.exclusiveRejectedTag,
        AgentNotificationType.exclusiveAccepted =>
          AppStrings.exclusiveAgencyTag,
        AgentNotificationType.unknown => AppStrings.notifications,
      };

  String get titleText => switch (type) {
        AgentNotificationType.exclusiveRejected =>
          AppStrings.exclusiveRejectedTitle,
        AgentNotificationType.exclusiveAccepted =>
          AppStrings.exclusiveAcceptedTitle,
        AgentNotificationType.unknown => AppStrings.notifications,
      };

  String previewMessage(String agentName) => switch (type) {
        AgentNotificationType.exclusiveRejected =>
          payload?['reason'] as String? ?? '...',
        AgentNotificationType.exclusiveAccepted =>
          AppStrings.congratulations(agentName),
        AgentNotificationType.unknown => '...',
      };

  String? get rejectionReason => payload?['reason'] as String?;

  String get formattedDate {
    final local = createdAt.toLocal();
    final hour = local.hour;
    final period = LocaleController.instance.isArabic
        ? (hour < 12 ? 'ص' : 'م')
        : (hour < 12 ? 'AM' : 'PM');
    final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');

    return '${local.year}/$month/$day, $hour12:$minute $period';
  }
}
