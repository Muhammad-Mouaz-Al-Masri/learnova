import 'package:learnova/Models/courses/quiz_attempt_model.dart';
import 'package:learnova/core/network/api_services.dart';

class QuizAttemptRepo {
  final ApiServices apiServices = ApiServices();

  /// جميع محاولات الطالب
  Future<List<QuizAttemptModel>> getAllAttempts() async {
    final result = await apiServices.get('student/attempts');
    final List<dynamic> data = result['data'] ?? [];
    return data.map((e) => QuizAttemptModel.fromJson(e)).toList();
  }

  /// محاولات كويز معين
  Future<List<QuizAttemptModel>> getAttemptsByQuiz(int quizId) async {
    final result = await apiServices.get('student/attempts/quiz/$quizId');
    final List<dynamic> data = result['data'] ?? [];
    return data.map((e) => QuizAttemptModel.fromJson(e)).toList();
  }

  /// تفاصيل محاولة واحدة
  Future<QuizAttemptModel> getAttemptById(int attemptId) async {
    final result = await apiServices.get('student/attempts/$attemptId');
    return QuizAttemptModel.fromJson(result['data']);
  }
}
