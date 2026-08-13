import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.0.2.2:8000/api/',
      headers: {
        "Content-Type": 'application/json',
        "Accept": 'application/json',
      },
    ),
  );

  DioClient() {
    // ✅ إضافة LogInterceptor لعرض جميع تفاصيل الطلب والاستجابة
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: true,
        error: true,
      ),
    );

    // ✅ Interceptor للتحكم بالتوكن
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final path = options.path; // مثال: student/courses/2

          print('🌐 Request to: $path');

          // تحديد إذا كان المسار عامًا (لا يحتاج توكن)
          final isPublic = _isPublicPath(path);

          if (isPublic) {
            print('🔓 Public endpoint, no token sent');
          } else {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('token');
            print('🔐 Token from storage: $token');

            if (token != null && token.isNotEmpty && token != "null") {
              options.headers["Authorization"] = 'Bearer $token';
              print('✅ Authorization header added');
            } else {
              print('⛔ No valid token found');
            }
          }

          return handler.next(options);
        },
      ),
    );
  }

  /// تتحقق مما إذا كان المسار عامًا ولا يحتاج إلى توكن
  bool _isPublicPath(String path) {
    if (path == 'student/categories' || path == 'student/courses') {
      return true;
    }
    // student/courses/category/{id}
    if (RegExp(r'^student\/courses\/category\/\d+$').hasMatch(path)) {
      return true;
    }
    // ❗️ السطر الجديد: أي مسار مثل student/courses/1 يصبح غير عام (يتطلب توكن)
    if (RegExp(r'^student\/courses\/\d+$').hasMatch(path)) {
      return false;
    }

    if (RegExp(r'^profile\/\d+$').hasMatch(path)) {
      return false;
    }
    return false;
  }

  Dio getDio() => _dio;
}
