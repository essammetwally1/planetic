import 'package:shared_preferences/shared_preferences.dart';

class UserStorageService {
  static const String _rememberMeKey = 'remember_me';
  static const String _userIdKey = 'user_id';

  static Future<void> saveUserCredentials({
    required String userId,
    required bool rememberMe,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setBool(_rememberMeKey, true);
      await prefs.setString(_userIdKey, userId);
    } else {
      await clearUserCredentials();
    }
  }

  static Future<String?> getStoredUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberMeKey) ?? false;
    if (!rememberMe) return null;
    return prefs.getString(_userIdKey);
  }

  static Future<void> clearUserCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, false);
    await prefs.remove(_userIdKey);
  }

  static Future<bool> isRememberMeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }
}
