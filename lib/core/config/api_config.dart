abstract final class ApiConfig {
  static const String baseUrl = 'https://api.takesprofit.com/api';

  static const String authCheckPath = '/agents/auth/check';
  static const String completeTourPath = '/agents/auth/complete-tour';
  static const String changeToExclusiveSubmitPath =
      '/agent-requests/send-request/change-to-exclusive-submit';
  static const String loginPath = '/agents/auth/issue-for-user';
  static const String agentMePath = '/agents/me';
  static const String calculateSalaryPath = '/agents/calculate-my-salary';
  static const String tradingStatisticsPath = '/trading-account/statistics';
  static const String notificationsUnreadCountPath =
      '/agent/notifications/unread-count';
  static const String notificationsPath = '/agent/notifications';
  static const String timelineStatsPath = '/trading-account/timeline-stats';
  static const String myTimelinePath = '/trading-account/my-timeline';
  static const String getClientsPath = '/trading-account/get-clients';
  static const String getSubIbsPath = '/trading-account/get-sub-ibs';
  static String showAccountPath(int clientId) =>
      '/trading-account/show-account/$clientId';
  static const String mt5CommissionsPath = '/mt5-commissions';
  static const String myClientsStatsPath = '/ib-statistics/my-clients-stats';
  static const String myCommissionsStatsPath =
      '/ib-statistics/my-statistics/commissions';
  static const String myLotsStatsPath = '/ib-statistics/my-statistics/lots';
  static const String myAgencyCountryFlowPath =
      '/ib-statistics/my-agency-country-flow';
  static const String myAgencyStatisticsPath =
      '/ib-statistics/my-agency-statistics';
  static const String mySalariesStatsPath =
      '/ib-statistics/my-statistics/salaries';
  static const String transactionsHistoryPath = '/agent/transactions/history';
  static const String tourNotesContentPath = '/agents/tour-notes/show-content';
  static const String publishingTasksProgressPath =
      '/agent-publishing/tasks/get-progress';
  static const String publishingSubmissionsAddPath =
      '/agent-publishing/submissions/add';
  static String publishingTaskMyHistoryPath(int taskId) =>
      '/agent-publishing/tasks/$taskId/my-history';
  static String publishingSubmitCompanyRequestPath(int submissionId) =>
      '/agent-publishing/submissions/$submissionId/submit-company-request';
  static const String dailyPostRequestPath = '/agent-daily-posts/request-post';
  static const String dailyPostActiveSharesPath =
      '/agent-daily-posts/shares/active-shares';
  static const String dailyPostMyHistoryPath =
      '/agent-daily-posts/shares/my-history';
  static String dailyPostSubmitSharePath(int shareId) =>
      '/agent-daily-posts/shares/$shareId/submit';
  static const String promoBonusMyCyclesPath =
      '/ib-promo-bonus/cycles/my-cycles';
  static String promoBonusEditCyclePath(int cycleId) =>
      '/ib-promo-bonus/cycles/$cycleId/edit-my-cycle';
  static String promoBonusCycleBatchesPath(int cycleId) =>
      '/ib-promo-bonus/cycles/$cycleId/cycle-batches';
  static const String promoBonusAddBatchPath = '/ib-promo-bonus/batches/add';
  static String promoBonusAddBeneficiaryPath(int batchId) =>
      '/ib-promo-bonus/batches/$batchId/add-beneficiary';
  static String promoBonusGetBeneficiariesPath(int batchId) =>
      '/ib-promo-bonus/batches/$batchId/get-beneficiaries';
  static String promoBonusDeleteBeneficiaryPath(int beneficiaryId) =>
      '/ib-promo-bonus/beneficiaries/$beneficiaryId/delete';
  static String promoBonusStartBatchPath(int batchId) =>
      '/ib-promo-bonus/batches/$batchId/start-my-batch';
  static String promoBonusCompleteBatchPath(int batchId) =>
      '/ib-promo-bonus/batches/$batchId/complete-my-batch';
}
