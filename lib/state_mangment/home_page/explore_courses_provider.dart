import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
import 'package:learnova/features/HomePage/courses/review_repo.dart';

class ExploreCoursesProvider extends ChangeNotifier {
  final CoursesRepo _repo = CoursesRepo();
  final ReviewRepo _reviewRepo = ReviewRepo();

  List<Course> _courses = [];
  bool _isLoading = false;
  String? _error;

  // ✅ خريطة لتخزين التقييمات لكل كورس
  final Map<int, double> _courseRatings = {};
  final Map<int, int> _courseReviewCounts = {};

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<int, double> get courseRatings => _courseRatings;
  Map<int, int> get courseReviewCounts => _courseReviewCounts;

  Future<void> fetchAllCourses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repo.getAllCourses();
      _courses = response.data;
      _isLoading = false;
      notifyListeners();

      // ✅ جلب التقييمات لكل كورس
      await _fetchRatingsForCourses();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ جلب التقييم لكل كورس على حدة
  Future<void> _fetchRatingsForCourses() async {
    for (var course in _courses) {
      try {
        final reviews = await _reviewRepo.getCourseReviews(course.id);
        if (reviews.isNotEmpty) {
          double sum = 0;
          for (var review in reviews) {
            sum += review.rating;
          }
          _courseRatings[course.id] = sum / reviews.length;
          _courseReviewCounts[course.id] = reviews.length;
        } else {
          _courseRatings[course.id] = 0.0;
          _courseReviewCounts[course.id] = 0;
        }
      } catch (e) {
        debugPrint('Failed to fetch rating for course ${course.id}: $e');
        _courseRatings[course.id] = 0.0;
        _courseReviewCounts[course.id] = 0;
      }
    }
    notifyListeners();
  }

  // ✅ دالة مساعدة للحصول على تقييم كورس
  double getCourseRating(int courseId) {
    return _courseRatings[courseId] ?? 0.0;
  }

  // ✅ دالة مساعدة للحصول على عدد التقييمات
  int getCourseReviewCount(int courseId) {
    return _courseReviewCounts[courseId] ?? 0;
  }
}
