import 'package:learnova/core/network/api_services.dart';

class ProgressRepo {
  final ApiServices _api = ApiServices();

  // جلب آخر تقدم للدرس
  Future<Map<String, dynamic>?> getProgress(int lessonId) async {
    try {
      final result = await _api.get('student/lesson/$lessonId/progress');
      return result['data'];
    } catch (e) {
      return null;
    }
  }

  // تحديث التقدم (عدد الثواني) واختيارياً إنهاء الدرس
  Future<void> updateProgress(
    int lessonId,
    int watchedSeconds, {
    bool isFinished = false,
  }) async {
    String query =
        'student/lesson/$lessonId/progress?watched_seconds=$watchedSeconds';
    if (isFinished) {
      query += '&is_finished=1';
    }
    await _api.post(query, null);
  }

  // وضع علامة "مكتمل" مباشرة
  Future<void> markCompleted(int lessonId) async {
    await _api.post('student/lesson/$lessonId/complete', null);
  }
}
