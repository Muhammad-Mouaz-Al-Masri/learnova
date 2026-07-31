import 'package:dio/dio.dart';

class ApiExceptions {
  static String handeError(DioException e) {
    // يمكنك استخراج رسالة الخطأ من DioException
    if (e.response != null) {
      return 'Server error: ${e.response?.statusCode} ${e.response?.statusMessage}';
    }
    return 'Network error: ${e.message}';
  }
}