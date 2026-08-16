// lib/core/config/api_config.dart

import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _baseUrlKey = 'api_base_url';
  static const String _storageKey = 'api_storage_base_url';

  // ✅ قيم افتراضية
  static String baseUrl = 'http://192.168.1.102:8000/api/';
  static String storageBaseUrl = 'http://192.168.1.102:8000';

  /// تحميل الإعدادات من SharedPreferences
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBase = prefs.getString(_baseUrlKey);
    final savedStorage = prefs.getString(_storageKey);

    if (savedBase != null && savedBase.isNotEmpty) {
      baseUrl = savedBase;
    }
    if (savedStorage != null && savedStorage.isNotEmpty) {
      storageBaseUrl = savedStorage;
    }
  }

  /// حفظ إعدادات جديدة
  static Future<void> save({
    required String apiBaseUrl,
    required String storageUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, apiBaseUrl);
    await prefs.setString(_storageKey, storageUrl);
    baseUrl = apiBaseUrl;
    storageBaseUrl = storageUrl;
  }
}
