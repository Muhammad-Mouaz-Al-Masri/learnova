import 'dart:async';
import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
import 'package:learnova/features/HomePage/courses/review_repo.dart';
import 'package:learnova/widgets/loading_widget.dart'; // استيراد withMinimumLoading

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
      await withMinimumLoading(() async {
        final courseRepo = CoursesRepo();
        course = await courseRepo.getCourseById(courseId);
        sections = course?.sections ?? [];
        await _fetchReviews();
        error = null;
      }());
    } catch (e) {
      error = e.toString();
    } finally {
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
