import 'package:dio/dio.dart';
import 'package:learnova/Models/courses/review_model.dart';
import 'package:learnova/core/network/api_services.dart';

class ReviewRepo {
  final ApiServices apiServices = ApiServices();

  // جلب المراجعات بدون توكن (باستخدام Dio مستقل)
  Future<List<ReviewModel>> getCourseReviews(int courseId) async {
    // إنشاء Dio جديد بدون أي interceptors
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://10.0.2.2:8000/api/',
        headers: {"Content-Type": "application/json"},
      ),
    );

    final response = await dio.get('courses/$courseId/reviews');
    final List<dynamic> data = response.data['data'] ?? [];
    return data
        .map((json) => ReviewModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // إرسال تقييم (يحتاج توكن)
  Future<Map<String, dynamic>> submitReview({
    required int courseId,
    required int rating,
    String? reviewText,
  }) async {
    String query = 'course_id=$courseId&rating=$rating';
    if (reviewText != null && reviewText.isNotEmpty) {
      query += '&review_text=$reviewText';
    }
    final result = await apiServices.post('student/reviews?$query', null);
    return result.data;
  }
}
