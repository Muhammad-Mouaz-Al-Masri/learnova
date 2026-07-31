// lib/state_mangment/course/course_details_provider.dart

import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';

class CourseDetailsProvider extends ChangeNotifier {
  final int courseId;
  Course? _course;
  List<SectionModel> _sections = [];
  bool _isLoading = false;
  String? _error;

  Course? get course => _course;
  List<SectionModel> get sections => _sections;
  bool get isLoading => _isLoading;
  String? get error => _error;

  CourseDetailsProvider({required this.courseId}) {
    _loadAll();
  }

  Future<void> _loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      final courseRepo = CoursesRepo();
      _course = await courseRepo.getCourseById(courseId);

      // ✅ الأقسام أصبحت داخل الكورس نفسه
      _sections = _course?.sections ?? [];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
