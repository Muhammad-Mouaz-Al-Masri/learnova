import 'package:shared_preferences/shared_preferences.dart';

class PrefHelper {
  static const String _tokenKey = 'token';
  static const String _guestModeKey = 'guest_mode';

  // ---- Token ----
  static Future<void> saveToken(String token) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_tokenKey);
  }

  static Future<void> removeToken() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove(_tokenKey);
  }

  // ---- Guest Mode ----
  static Future<void> setGuestMode(bool value) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(_guestModeKey, value);
  }

  static Future<bool> isGuestMode() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getBool(_guestModeKey) ?? false;
  }

  static Future<void> clearGuestMode() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove(_guestModeKey);
  }
}