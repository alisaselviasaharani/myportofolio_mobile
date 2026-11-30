import 'package:shared_preferences/shared_preferences.dart';

class IntroStore {
  const IntroStore._();

  static const String _key = 'onboarding_seen';

  static Future<bool> hasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markOnboardingSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (_) {
      // abaikan, onboarding tampil lagi di peluncuran berikutnya
    }
  }
}
