import 'dart:convert';

import '../../../core/config/api_config.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/tiers/agent_tier_service.dart';
import '../../clients/models/clients_tour_content.dart';
import '../models/stage_path_models.dart';

class StagePathTourContent {
  const StagePathTourContent({
    required this.currentRank,
    required this.nextRank,
  });

  final ClientsTourStepContent currentRank;
  final ClientsTourStepContent? nextRank;
}

class StagePathTourRepository {
  Future<StagePathTourContent> fetch(StagePathPageData data) async {
    const arKey = 'STAGE_PATH_TOUR_AR';
    const enKey = 'STAGE_PATH_TOUR_EN';

    try {
      final response = await ApiClient.post(
        ApiConfig.tourNotesContentPath,
        body: {
          'keys': [arKey, enKey],
        },
        auth: true,
      );

      final parsed = jsonDecode(response.body);
      if (response.statusCode == 200 &&
          parsed is Map<String, dynamic> &&
          parsed['success'] == true &&
          parsed['data'] is Map<String, dynamic>) {
        final key = LocaleController.instance.isArabic ? arKey : enKey;
        final selected = (parsed['data'] as Map<String, dynamic>)[key];
        if (selected is Map<String, dynamic>) {
          return _parseRemote(selected, data);
        }
      }
    } catch (_) {
      // Fall back to locally built copy.
    }

    return _buildFallback(data);
  }

  StagePathTourContent _parseRemote(
    Map<String, dynamic> json,
    StagePathPageData data,
  ) {
    final tour = ClientsTourContent.fromJson(json);
    final current = tour['currentRank'] ?? tour['currentStage'];
    final next = tour['nextRank'] ?? tour['nextStage'];

    if (current != null) {
      return StagePathTourContent(
        currentRank: _applyPlaceholders(current, data),
        nextRank: next != null ? _applyPlaceholders(next, data) : null,
      );
    }

    return _buildFallback(data);
  }

  StagePathTourContent _buildFallback(StagePathPageData data) {
    final currentItem = data.items.firstWhere(
      (item) => item.state == StagePathTierState.current,
      orElse: () => data.items.first,
    );
    final nextItem = data.items
        .where((item) => item.state == StagePathTierState.next)
        .firstOrNull;

    return StagePathTourContent(
      currentRank: ClientsTourStepContent(
        title: AppStrings.stagePathTourCurrentTitle,
        description:
            '${currentItem.tierName}\n${currentItem.programLabel}',
      ),
      nextRank: nextItem == null
          ? null
          : ClientsTourStepContent(
              title: AppStrings.stagePathTourNextTitle,
              description: _nextRankDescription(nextItem),
            ),
    );
  }

  ClientsTourStepContent _applyPlaceholders(
    ClientsTourStepContent step,
    StagePathPageData data,
  ) {
    final currentItem = data.items.firstWhere(
      (item) => item.state == StagePathTierState.current,
      orElse: () => data.items.first,
    );
    final nextItem = data.items
        .where((item) => item.state == StagePathTierState.next)
        .firstOrNull;

    var description = step.description
        .replaceAll('{{rankName}}', currentItem.tierName)
        .replaceAll('{{programLabel}}', currentItem.programLabel)
        .replaceAll('{{nextRankName}}', nextItem?.tierName ?? '');

    if (nextItem != null) {
      description = description.replaceAll(
        '{{nextRankDetails}}',
        _nextRankDescription(nextItem),
      );
    }

    return ClientsTourStepContent(
      title: step.title
          .replaceAll('{{rankName}}', currentItem.tierName)
          .replaceAll('{{nextRankName}}', nextItem?.tierName ?? ''),
      description: description,
    );
  }

  String _nextRankDescription(StagePathTierItem item) {
    final formatter = AgentTierService.instance;
    final lines = <String>[];

    for (final progress in item.progressItems) {
      lines.add(
        '${progress.label}: ${formatter.formatCount(progress.current)} / '
        '${formatter.formatCount(progress.target)} (${progress.percentText})',
      );
    }

    if (item.requirementsPreview != null &&
        item.requirementsPreview!.isNotEmpty) {
      lines.add(item.requirementsPreview!);
    }

    return lines.join('\n');
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    return iterator.current;
  }
}
