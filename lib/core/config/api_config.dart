abstract final class ApiConfig {
  static const String baseUrl = 'https://api.takesprofit.com/api';

  static const String authCheckPath = '/agents/auth/check';
  static const String loginPath = '/agents/auth/issue-for-user';
  static const String agentMePath = '/agents/me';
  static const String calculateSalaryPath = '/agents/calculate-my-salary';
  static const String tradingStatisticsPath = '/trading-account/statistics';
  static const String notificationsUnreadCountPath =
      '/agent/notifications/unread-count';
  static const String notificationsPath = '/agent/notifications';
}
