// lib/core/local/onboarding_prefs.dart
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPrefs {
  static const _key = 'onboarding_seen';

  static Future<bool> isSeen() async {
    await SharedPreferences.getInstance();
    // return sp.getBool(_key) ?? false;
    return false;
  }

  static Future<void> markSeen() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_key, true);
  }
}
