import 'package:learnova/Models/courses/question_model.dart';
import 'package:learnova/core/network/api_services.dart';

class QuestionRepo {
  final ApiServices apiServices = ApiServices();

  Future<List<QuestionModel>> getQuestionsByQuizId(
    int courseId,
    int quizId,
  ) async {
    final result = await apiServices.get(
      '/questions?course_id=$courseId&quizz_id=$quizId',
    );
    final List<dynamic> data = result['data'];
    return data
        .map((json) => QuestionModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
