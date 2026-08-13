import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/review_model.dart';
import 'package:learnova/features/HomePage/courses/review_repo.dart';

class ReviewAndRateProvider extends ChangeNotifier {
  final int courseId;
  final bool isEnrolled;

  List<ReviewModel> _allReviews = [];
  List<ReviewModel> _filteredReviews = [];
  bool _isLoading = false;
  String? _error;
  String _selectedFilter = 'All';
  String _selectedSort = 'Latest';
  double _averageRating = 0.0;
  int _totalReviews = 0;
  Map<int, double> _ratingDistribution = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};

  ReviewAndRateProvider({required this.courseId, required this.isEnrolled}) {
    loadReviews();
  }

  List<ReviewModel> get reviews => _filteredReviews;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;
  String get selectedSort => _selectedSort;
  double get averageRating => _averageRating;
  int get totalReviews => _totalReviews;
  Map<int, double> get ratingDistribution => _ratingDistribution;

  Future<void> loadReviews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allReviews = await ReviewRepo().getCourseReviews(courseId);
      _totalReviews = _allReviews.length;
      _calculateStats();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateStats() {
    if (_allReviews.isEmpty) {
      _averageRating = 0;
      _ratingDistribution = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
      return;
    }
    double sum = 0;
    Map<int, int> counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (var r in _allReviews) {
      sum += r.rating;
      counts[r.rating] = (counts[r.rating] ?? 0) + 1;
    }
    _averageRating = sum / _allReviews.length;
    _ratingDistribution = {};
    for (int i = 5; i >= 1; i--) {
      _ratingDistribution[i] = _totalReviews > 0
          ? counts[i]! / _totalReviews
          : 0;
    }
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    _applyFilters();
    notifyListeners();
  }

  void setSort(String sort) {
    _selectedSort = sort;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    List<ReviewModel> filtered = List.from(_allReviews);

    switch (_selectedFilter) {
      case '5 Stars':
        filtered = filtered.where((r) => r.rating == 5).toList();
        break;
      case '4 Stars':
        filtered = filtered.where((r) => r.rating == 4).toList();
        break;
      case '3 Stars':
        filtered = filtered.where((r) => r.rating == 3).toList();
        break;
      case '2 Stars':
        filtered = filtered.where((r) => r.rating == 2).toList();
        break;
      case '1 Star':
        filtered = filtered.where((r) => r.rating == 1).toList();
        break;
    }

    switch (_selectedSort) {
      case 'Latest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'Oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'Highest Rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    _filteredReviews = filtered;
    notifyListeners(); // ✅ تأكيد تحديث الواجهة
  }

  Future<bool> submitReview(int rating, String? reviewText) async {
    if (!isEnrolled) {
      _error = 'You must be enrolled to write a review.';
      notifyListeners();
      return false;
    }

    try {
      await ReviewRepo().submitReview(
        courseId: courseId,
        rating: rating,
        reviewText: reviewText,
      );
      await loadReviews();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
