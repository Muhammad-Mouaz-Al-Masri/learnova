// lib/features/HomePage/courses/sections_repo.dart
import 'package:learnova/Models/courses/lesson_model.dart';
import 'package:learnova/Models/courses/section_model.dart';

import 'package:learnova/core/network/api_services.dart';

class SectionsRepo {
  final ApiServices apiServices = ApiServices();

  Future<List<SectionModel>> getSectionsByCourseId(int courseId) async {
    // 🔁 استخدم المسار الصحيح الذي نجح معك في Postman
    final result = await apiServices.get('student/courses/$courseId/sections');

    final List<dynamic> data = result['data'] ?? [];
    return data.map((json) => SectionModel.fromJson(json)).toList();
  }

  Future<List<LessonModel>> getLessonsBySectionId(int sectionId) async {
    final result = await apiServices.get(
      'instructor/sections/$sectionId/lessons',
    );
    final List<dynamic> data = result['data'] ?? [];
    return data.map((json) => LessonModel.fromJson(json)).toList();
  }
}
