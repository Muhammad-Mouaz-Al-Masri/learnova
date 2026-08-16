import 'dart:async';

import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
import 'package:learnova/features/HomePage/courses/review_repo.dart'; // أضف الاستيراد

class CourseDetailsProvider extends ChangeNotifier {
  final int courseId;
  Course? course;
  List<SectionModel> sections = [];
  bool isLoading = false;
  String? error;

  double averageRating = 0.0;
  int totalReviews = 0;

  CourseDetailsProvider({required this.courseId}) {
    loadCourse();
  }

  Future<void> loadCourse() async {
    isLoading = true;
    notifyListeners();
    try {
      final courseRepo = CoursesRepo();
      course = await courseRepo.getCourseById(courseId);
      sections = course?.sections ?? [];

      // جلب المراجعات لحساب التقييم
      await _fetchReviews();
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      Timer.periodic(Duration(seconds: 10), (timer) {});
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchReviews() async {
    try {
      final reviewRepo = ReviewRepo();
      final reviews = await reviewRepo.getCourseReviews(courseId);
      if (reviews.isNotEmpty) {
        totalReviews = reviews.length;
        double sum = 0;
        for (var r in reviews) {
          sum += r.rating;
        }
        averageRating = sum / reviews.length;
      } else {
        averageRating = 0.0;
        totalReviews = 0;
      }
    } catch (e) {
      debugPrint('Failed to fetch reviews: $e');
    }
  }
}
