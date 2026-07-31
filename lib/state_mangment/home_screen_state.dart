import 'package:flutter/material.dart';
import 'package:learnova/Models/Home_page/categorie.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/course_response.dart';
import 'package:learnova/features/HomePage/categories/categories_repo.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';

class HomeScreenState extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  int selectedCategoryIndex = 0; // 0 = All
  int currentNavIndex = 0;

  bool fetchingCourses = false;
  List<Course>? courses;
  String? coursesError;

  bool fetchingCategories = false;
  List<Category>? categories;

  // --- دوال الفئات ---
  Future<void> fetchAllCategories() async {
    CategoriesRepo repo = CategoriesRepo();
    try {
      fetchingCategories = true;
      notifyListeners();
      CategoryResponse response = await repo.getAllCategories();
      categories = response.data;
      fetchingCategories = false;
      notifyListeners();
    } catch (error) {
      print("Error fetching categories: $error");
      fetchingCategories = false;
      categories = [];
      notifyListeners();
    }
  }

  // --- دوال الكورسات ---
  Future<void> fetchAllCourses() async {
    CoursesRepo repo = CoursesRepo();
    try {
      fetchingCourses = true;
      coursesError = null;
      notifyListeners();
      CourseResponse response = await repo.getAllCourses();
      courses = response.data;
      fetchingCourses = false;
      notifyListeners();
    } catch (error) {
      print('❌ خطأ في جلب الكورسات: $error');
      fetchingCourses = false;
      coursesError = error.toString();
      courses = [];
      notifyListeners();
    }
  }

  // ✅ عند النقر على شريحة فئة
  void setCategory(int index) {
    if (selectedCategoryIndex == index) return; // لا داعي لإعادة التحميل
    selectedCategoryIndex = index;
    notifyListeners();
    _loadCoursesForCurrentCategory();
  }

  // ✅ جلب الكورسات حسب التصنيف الحالي
  Future<void> _loadCoursesForCurrentCategory() async {
    final CoursesRepo repo = CoursesRepo();
    try {
      fetchingCourses = true;
      coursesError = null;
      notifyListeners();

      CourseResponse response;
      if (selectedCategoryIndex == 0 ||
          categories == null ||
          categories!.isEmpty) {
        // "All" أو لا توجد فئات بعد
        response = await repo.getAllCourses();
      } else {
        final categoryId = categories![selectedCategoryIndex].id;
        response = await repo.getCoursesByCategory(categoryId);
      }

      courses = response.data;
      fetchingCourses = false;
      notifyListeners();
    } catch (error) {
      print('❌ خطأ في جلب الكورسات للتصنيف: $error');
      fetchingCourses = false;
      coursesError = error.toString();
      courses = [];
      notifyListeners();
    }
  }

  // ✅ التحميل الأولي: فئات ثم كورسات (تُستدعى مرة واحدة)
  Future<void> initialLoad() async {
    await fetchAllCategories();
    await _loadCoursesForCurrentCategory();
  }

  // --- شريط التنقل السفلي ---
  void setNavIndex(int index) {
    currentNavIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
