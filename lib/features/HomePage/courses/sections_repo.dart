// lib/features/HomePage/courses/sections_repo.dart
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/core/network/api_services.dart';

class SectionsRepo {
  final ApiServices apiServices = ApiServices();

  Future<List<SectionModel>> getSectionsByCourseId(int courseId) async {
    // نحاول المسار الطلابي أولاً، فإن فشل نستخدم المدرب (قد يكون متاحًا مؤقتًا)
    try {
      final result = await apiServices.get(
        'student/courses/$courseId/sections',
      );
      final List<dynamic> data = result['data'] ?? [];
      return data.map((json) => SectionModel.fromJson(json)).toList();
    } catch (_) {
      // المسار الطلابي غير موجود، نستخدم مسار المدرب
      try {
        final result = await apiServices.get(
          'instructor/courses/$courseId/sections',
        );
        final List<dynamic> data = result['data'] ?? [];
        return data.map((json) => SectionModel.fromJson(json)).toList();
      } catch (e) {
        // لا توجد أقسام متاحة بأي طريقة
        return [];
      }
    }
  }
}
