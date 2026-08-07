import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
import 'package:learnova/core/network/api_services.dart';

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
      _sections = _course?.sections ?? [];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<SectionModel>> _fetchSections() async {
    final api = ApiServices();

    // المحاولة الأولى: المسار الطلابي
    try {
      final result = await api.get('student/courses/$courseId/sections');
      return _parseSections(result);
    } catch (_) {}

    // المحاولة الثانية: المسار المدرب
    try {
      final result = await api.get('instructor/courses/$courseId/sections');
      return _parseSections(result);
    } catch (_) {}

    // المحاولة الثالثة: هل الأقسام داخل course نفسه؟
    if (_course?.sections != null && _course!.sections.isNotEmpty) {
      return _course!.sections;
    }

    // لا توجد أقسام على الإطلاق
    return [];
  }

  List<SectionModel> _parseSections(dynamic response) {
    final List<dynamic> data = response['data'] ?? [];
    return data.map((e) => SectionModel.fromJson(e)).toList();
  }
}
