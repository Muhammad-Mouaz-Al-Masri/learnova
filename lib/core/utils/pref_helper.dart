import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefHelper {
  static const String _tokenKey = 'token';
  static const String _guestModeKey = 'guest_mode';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userFullNameKey = 'user_full_name';
  static const String _userEmailKey = 'user_email';
  static const String _userPhoneKey = 'user_phone';
  static const String _userAvatarKey = 'user_avatar';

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

  // ---- User Data ----
  static Future<void> saveUserId(int id) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setInt(_userIdKey, id);
  }

  static Future<int?> getUserId() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getInt(_userIdKey);
  }

  static Future<void> saveUserFullName(String fullName) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_userFullNameKey, fullName);
  }

  static Future<String?> getUserFullName() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_userFullNameKey);
  }

  static Future<void> saveUserEmail(String email) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_userEmailKey, email);
  }

  static Future<String?> getUserEmail() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_userEmailKey);
  }

  static Future<void> saveUserPhone(String phone) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_userPhoneKey, phone);
  }

  static Future<String?> getUserPhone() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_userPhoneKey);
  }

  static Future<void> saveUserAvatar(String avatarUrl) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_userAvatarKey, avatarUrl);
  }

  static Future<String?> getUserAvatar() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_userAvatarKey);
  }

  // ✅ حفظ جميع بيانات المستخدم دفعة واحدة
  static Future<void> saveUserData({
    required int id,
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setInt(_userIdKey, id);
    await pref.setString(_userFullNameKey, fullName);
    await pref.setString(_userEmailKey, email);
    await pref.setString(_userPhoneKey, phone);
    if (avatarUrl != null) {
      await pref.setString(_userAvatarKey, avatarUrl);
    }
  }

  // ✅ مسح جميع بيانات المستخدم
  static Future<void> clearUserData() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove(_userIdKey);
    await pref.remove(_userFullNameKey);
    await pref.remove(_userEmailKey);
    await pref.remove(_userPhoneKey);
    await pref.remove(_userAvatarKey);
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

  // lib/core/utils/pref_helper.dart

  static const String _baseUrlKey = 'base_url';

  static Future<void> saveBaseUrl(String url) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_baseUrlKey, url);
  }

  static Future<String?> getBaseUrl() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_baseUrlKey);
  }

  static const String _homeTutorialShownKey = 'home_tutorial_shown';

  static Future<void> setHomeTutorialShown() async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(_homeTutorialShownKey, true);
  }

  static Future<bool> isHomeTutorialShown() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getBool(_homeTutorialShownKey) ?? false;
  }

  // ---- Last Watched Video ----
  static const String _lastVideo1Key = 'last_video_1';
  static const String _lastVideo2Key = 'last_video_2';

  static Future<void> saveLastVideo1(String videoId) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_lastVideo1Key, videoId);
    debugPrint('🟢 حفظ last_video_1 = $videoId');
  }

  static Future<String?> getLastVideo1() async {
    final pref = await SharedPreferences.getInstance();
    final value = pref.getString(_lastVideo1Key);
    debugPrint('🟢 قراءة last_video_1 = $value');
    return value;
  }

  static Future<void> saveLastVideo2(String videoId) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_lastVideo2Key, videoId);
    debugPrint('🟢 حفظ last_video_2 = $videoId');
  }

  static Future<String?> getLastVideo2() async {
    final pref = await SharedPreferences.getInstance();
    final value = pref.getString(_lastVideo2Key);
    debugPrint('🟢 قراءة last_video_2 = $value');
    return value;
  }
}
