// lib/Models/courses/single_course.dart

import 'course.dart';

class SingleCourseResponse {
  final Course course;

  SingleCourseResponse({required this.course});

  factory SingleCourseResponse.fromJson(Map<String, dynamic> json) {
    return SingleCourseResponse(course: Course.fromJson(json['data'] ?? {}));
  }
}
