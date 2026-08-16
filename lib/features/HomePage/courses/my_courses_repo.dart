import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/core/network/api_services.dart';

class MyCoursesRepo {
  final ApiServices apiServices = ApiServices();

  Future<List<Course>> getMyCourses() async {
    try {
      final result = await apiServices.get('student/courses/my-courses/show');
      final data = result['data'] as Map<String, dynamic>;
      final coursesList = data['courses'] as List<dynamic>;
      return coursesList.map((e) => Course.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
