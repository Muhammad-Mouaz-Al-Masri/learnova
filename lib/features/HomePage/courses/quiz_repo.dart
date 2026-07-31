import 'package:flutter/material.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/features/HomePage/courses/quiz_model.dart';

class QuizRepo {
  final ApiServices apiServices = ApiServices();

  Future<List<QuizModel>> getQuizzesBySectionId(int sectionId) async {
    try {
      final result = await apiServices.get('sections/$sectionId/quizzs');
      final dynamic data = result['data'];

      if (data is List) {
        // إذا كان مصفوفة (كما كان سابقاً)
        return data
            .map((json) => QuizModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else if (data is Map) {
        // إذا كان كائن واحد (الجديد)
        return [QuizModel.fromJson(data as Map<String, dynamic>)];
      }
      return [];
    } catch (e) {
      debugPrint('QuizRepo error: $e');
      return [];
    }
  }

  Future<QuizModel> getQuizById(int quizId) async {
    final result = await apiServices.get('sections/quizzs/$quizId');
    return QuizModel.fromJson(result['data'] as Map<String, dynamic>);
  }
}
