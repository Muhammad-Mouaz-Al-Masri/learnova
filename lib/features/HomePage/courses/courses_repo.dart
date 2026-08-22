// lib/features/HomePage/courses/courses_repo.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/course_response.dart';
import 'package:learnova/Models/courses/single_course.dart';
import 'package:learnova/core/network/api_services.dart';

class CoursesRepo {
  final ApiServices apiServices = ApiServices();

  Future<CourseResponse> getAllCourses() async {
    try {
      final result = await apiServices.get('student/courses');

      Map<String, dynamic> jsonMap;
      if (result is Response) {
        jsonMap = result.data as Map<String, dynamic>;
      } else if (result is Map<String, dynamic>) {
        jsonMap = result;
      } else {
        throw Exception('Unexpected response type: ${result.runtimeType}');
      }

      final response = CourseResponse.fromJson(jsonMap);
      print('✅ Success: ${response.data.length} courses fetched');
      return response;
    } catch (e) {
      print('❌ Error in CoursesRepo.getAllCourses: $e');
      rethrow;
    }
  }

  Future<CourseResponse> getCoursesByCategory(int categoryId) async {
    final result = await apiServices.get(
      'student/courses/category/$categoryId',
    );
    final jsonMap = (result is Response)
        ? result.data as Map<String, dynamic>
        : result as Map<String, dynamic>;
    return CourseResponse.fromJson(jsonMap);
  }

  Future<Course> getCourseById(int id) async {
    final result = await apiServices.get('student/courses/$id');
    final jsonMap = (result is Response)
        ? result.data as Map<String, dynamic>
        : result as Map<String, dynamic>;
    final response = SingleCourseResponse.fromJson(jsonMap);
    print(response.course.title);
    print(response.course.teacher);
    return response.course;
  }

  // في CoursesRepo
  // في ملف courses_repo.dart
  Future<CourseResponse> getFilteredCourses(
    Map<String, dynamic> filters,
  ) async {
    // بناء query string يدويًا لأن Dio لا يحول القوائم تلقائيًا إلى صيغة []
    final queryString = StringBuffer();
    filters.forEach((key, value) {
      if (value is List) {
        for (final item in value) {
          queryString.write(
            '${Uri.encodeComponent(key)}[]=${Uri.encodeComponent(item.toString())}&',
          );
        }
      } else {
        queryString.write(
          '${Uri.encodeComponent(key)}=${Uri.encodeComponent(value.toString())}&',
        );
      }
    });
    // حذف آخر &
    final query = queryString.toString();
    final cleanQuery = query.endsWith('&')
        ? query.substring(0, query.length - 1)
        : query;

    final result = await apiServices.get('student/courses?$cleanQuery');
    return CourseResponse.fromJson(result);
  }

  // ✅ جلب الكورسات المقترحة
  Future<List<Course>> getSuggestedCourses() async {
    try {
      final result = await apiServices.get('student/courses/suggested');
      final List<dynamic> data = result['data'] ?? [];
      return data.map((e) => Course.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // ✅ جلب الكورسات الأعلى تقييماً
  Future<List<Course>> getTopRatedCourses() async {
    try {
      final result = await apiServices.get('student/courses/top-rated');
      final List<dynamic> data = result['data'] ?? [];
      return data.map((e) => Course.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCertificateStatus(int courseId) async {
    try {
      final result = await apiServices.get(
        'student/certificates/hasCertificate?course_id=$courseId',
      );
      // result هو Map<String, dynamic>
      return result['data'] as Map<String, dynamic>? ??
          {'has_certificate': false};
    } catch (e) {
      debugPrint('❌ getCertificateStatus error: $e');
      return {'has_certificate': false};
    }
  }
}
