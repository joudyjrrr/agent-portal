import 'package:shared_preferences/shared_preferences.dart';

abstract final class OnboardingStorage {
  static const _generalInviteCompletedKey = 'general_tour_invite_completed';

  static Future<bool> hasCompletedGeneralInvite() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_generalInviteCompletedKey) ?? false;
  }

  static Future<void> markGeneralInviteCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_generalInviteCompletedKey, true);
  }
}
