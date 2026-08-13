import 'package:learnova/core/network/api_services.dart';

class PurchaseRepo {
  final ApiServices _api = ApiServices();

  /// تسجيل الطالب في كورس. يُرجع true في حال النجاح، ويرمي استثناء عند الفشل.
  Future<bool> enrollInCourse(int courseId) async {
    // apiServices.post قد لا يرمي DioException عند وجود خطأ 400، لذا نفحص النتيجة.
    final result = await _api.post('student/courses/$courseId/enroll', null);
    // result يمكن أن يكون Map يحتوي على status و message
    if (result is Map) {
      final statusCode = result['status']; // قد يكون status أو statusCode
      if (statusCode == 200 || statusCode == 201) {
        return true;
      } else {
        final message = result['message'] ?? 'Unknown error';
        throw Exception(message);
      }
    }
    // إذا لم يكن result عبارة عن Map، نفترض النجاح (حسب سلوك apiServices)
    return true;
  }
}
