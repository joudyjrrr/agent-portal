import '../models/publishing_task.dart';

enum TaskRankLockOverlay {
  exclusiveUpgrade,
  nextRank,
}

/// Access rules for Tasks & Offers based on [agentRankId] from auth check.
class TasksOffersAccess {
  const TasksOffersAccess(this.agentRankId);

  final int agentRankId;

  /// Regular agency ranks 2–5.
  bool get isRegularAgency => agentRankId >= 2 && agentRankId <= 5;

  /// First exclusive rank — limited tasks, salary banner header.
  bool get isEntryExclusiveRank => agentRankId == 6;

  /// Full exclusive agency (rank 7+).
  bool get isFullExclusiveAgency => agentRankId >= 7;

  /// Exclusive agency and above (rank 6+).
  bool get isExclusiveAgency => agentRankId >= 6;

  bool taskAllowed(PublishingTask task) {
    if (isEntryExclusiveRank) {
      return task.isDailyPost || task.isWeeklyAnalysis;
    }
    if (!isRegularAgency) return true;
    if (task.isDailyPost) return true;
    if (task.isWeeklyAnalysis && agentRankId >= 4 && agentRankId <= 5) {
      return true;
    }
    return false;
  }

  TaskRankLockOverlay? taskLockOverlay(PublishingTask task) {
    if (taskAllowed(task)) return null;
    if (isRegularAgency) return TaskRankLockOverlay.exclusiveUpgrade;
    if (isEntryExclusiveRank) return TaskRankLockOverlay.nextRank;
    return null;
  }

  bool submitEnabled(PublishingTask task) {
    if (!taskAllowed(task)) return false;
    return task.canSubmit;
  }

  bool mySubmissionsEnabled(PublishingTask task) {
    return taskAllowed(task);
  }

  bool requestDailyPostEnabled(PublishingTask task) {
    if (!task.isDailyPost) return false;
    return taskAllowed(task) && task.canSubmit;
  }

  bool incompleteSharesEnabled(PublishingTask task) {
    if (!task.isDailyPost) return false;
    return taskAllowed(task);
  }

  bool get canTourDailyPostsTask => isRegularAgency;

  bool get canTourWeeklyAnalysisTask =>
      isRegularAgency && agentRankId >= 4 && agentRankId <= 5;
}
