// lib/features/HomePage/courses/lessons_repo.dart (أو أي مكان)

import 'package:learnova/Models/courses/lesson_model.dart';
import 'package:learnova/Models/courses/single_lesson_response.dart';
import 'package:learnova/core/network/api_services.dart';

class LessonsRepo {
  final ApiServices apiServices = ApiServices();

  /// جلب درس واحد بواسطة معرفه
  Future<LessonModel> getLessonById(int lessonId) async {
    final result = await apiServices.get('student/lessons/$lessonId');
    final response = LessonResponse.fromJson(result);
    return response.lesson;
  }

  /// جلب جميع دروس كورس معين (إذا وجد endpoint)
  Future<List<LessonModel>> getLessonsByCourseId(int courseId) async {
    final result = await apiServices.get('student/courses/$courseId/lessons');
    // بفرض أن الاستجابة تحتوي على data قائمة دروس
    final List<dynamic> list = result['data'] ?? [];
    return list.map((e) => LessonModel.fromJson(e)).toList();
  }
}