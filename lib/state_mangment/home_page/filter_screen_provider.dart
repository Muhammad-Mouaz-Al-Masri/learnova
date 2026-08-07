import 'package:flutter/material.dart';
import 'package:learnova/Models/Home_page/categorie.dart';

enum CourseStatusFilter { all, active, inactive }

class FilterProvider extends ChangeNotifier {
  CourseStatusFilter _selectedStatus = CourseStatusFilter.all;
  CourseStatusFilter get selectedStatus => _selectedStatus;

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  final List<int> _selectedCategoryIds = []; // تغيير إلى List
  List<int> get selectedCategoryIds => _selectedCategoryIds;

  RangeValues _priceRange = const RangeValues(0, 300);
  final double _minPrice = 0;
  final double _maxPrice = 300;

  RangeValues get priceRange => _priceRange;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;

  String? _searchQuery;
  String? get searchQuery => _searchQuery;

  void setSearchQuery(String? query) {
    _searchQuery = query;
  }

  void setCategories(List<Category> cats) {
    _categories = cats;
    notifyListeners();
  }

  void setCourseStatus(CourseStatusFilter status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void selectAllCategories() {
    _selectedCategoryIds.clear();
    notifyListeners();
  }

  void toggleCategory(int id) {
    if (_selectedCategoryIds.contains(id)) {
      _selectedCategoryIds.remove(id);
    } else {
      _selectedCategoryIds.add(id);
    }
    notifyListeners();
  }

  void setPriceRange(RangeValues values) {
    _priceRange = values;
    notifyListeners();
  }

  void resetFilters() {
    _selectedStatus = CourseStatusFilter.all;
    _selectedCategoryIds.clear();
    _priceRange = const RangeValues(0, 300);
    notifyListeners();
  }

  /// تحويل الفلاتر إلى خريطة معاملات للـ API
  Map<String, dynamic> get filters {
    final params = <String, dynamic>{};

    // النص البحثي
    if (_searchQuery != null && _searchQuery!.trim().isNotEmpty) {
      params['search'] = _searchQuery!.trim();
    }

    // حالة الكورس
    if (_selectedStatus == CourseStatusFilter.active) {
      params['status'] = 'active';
    } else if (_selectedStatus == CourseStatusFilter.inactive) {
      params['status'] = 'inactive';
    }

    // التصنيفات كمصفوفة حقيقية
    if (_selectedCategoryIds.isNotEmpty) {
      params['category_ids'] = _selectedCategoryIds; // قائمة int
    }

    // السعر
    params['min_price'] = _priceRange.start.toInt();
    params['max_price'] = _priceRange.end.toInt();

    return params;
  }
}
