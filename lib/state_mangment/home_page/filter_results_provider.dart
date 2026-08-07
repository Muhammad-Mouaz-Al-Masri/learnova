import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';

enum ViewType { list, grid }

enum SortOption { nameAsc, nameDesc, priceAsc, priceDesc }

class FilterResultsProvider extends ChangeNotifier {
  final Map<String, dynamic> filters;
  List<Course> _courses = [];
  bool _isLoading = false;
  String? _error;

  ViewType _viewType = ViewType.list;
  SortOption _sortOption = SortOption.priceAsc; // افتراضي

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ViewType get viewType => _viewType;
  SortOption get sortOption => _sortOption;

  FilterResultsProvider({required this.filters}) {
    fetchResults();
  }

  void setViewType(ViewType type) {
    _viewType = type;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    _applySort();
    notifyListeners();
  }

  Future<void> fetchResults() async {
    _isLoading = true;
    notifyListeners();
    try {
      final repo = CoursesRepo();
      final response = await repo.getFilteredCourses(filters);
      _courses = response.data;
      _applySort();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applySort() {
    switch (_sortOption) {
      case SortOption.nameAsc:
        _courses.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortOption.nameDesc:
        _courses.sort((a, b) => b.title.compareTo(a.title));
        break;
      case SortOption.priceAsc:
        _courses.sort(
          (a, b) => (double.tryParse(a.price) ?? 0).compareTo(
            double.tryParse(b.price) ?? 0,
          ),
        );
        break;
      case SortOption.priceDesc:
        _courses.sort(
          (a, b) => (double.tryParse(b.price) ?? 0).compareTo(
            double.tryParse(a.price) ?? 0,
          ),
        );
        break;
    }
  }

  String getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.nameAsc:
        return 'Name: A to Z';
      case SortOption.nameDesc:
        return 'Name: Z to A';
      case SortOption.priceAsc:
        return 'Price: Low to High';
      case SortOption.priceDesc:
        return 'Price: High to Low';
    }
  }
}
