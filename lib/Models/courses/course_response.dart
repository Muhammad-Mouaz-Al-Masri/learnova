// lib/Models/courses/course_response.dart

import 'course.dart';

class Pagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  Pagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      total: json['total'] ?? 0,
      hasMore: json['has_more'] ?? false,
    );
  }
}

class CourseResponse {
  final List<Course> data;
  final Pagination? pagination;

  CourseResponse({required this.data, this.pagination});

  factory CourseResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'];
    List<dynamic> coursesList;

    if (dataMap is Map<String, dynamic>) {
      coursesList = dataMap['courses'] as List<dynamic>? ?? [];
      return CourseResponse(
        data: coursesList.map((e) => Course.fromJson(e)).toList(),
        pagination: dataMap.containsKey('pagination')
            ? Pagination.fromJson(dataMap['pagination'])
            : null,
      );
    } else if (dataMap is List) {
      coursesList = dataMap;
      return CourseResponse(
        data: coursesList.map((e) => Course.fromJson(e)).toList(),
      );
    }

    throw Exception('Unexpected data format');
  }
}
