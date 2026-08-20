import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _baseUrlKey = 'api_base_url';
  static const String _storageKey = 'api_storage_base_url';

  // قيم افتراضية (يمكن تغييرها حسب الحاجة)
  static String baseUrl = 'https://swirl-prankish-disprove.ngrok-free.dev/api/';
  static String storageBaseUrl =
      'https://swirl-prankish-disprove.ngrok-free.dev';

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

  /// حفظ إعدادات جديدة (يحفظ الرابط كما هو دون تعديل)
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
