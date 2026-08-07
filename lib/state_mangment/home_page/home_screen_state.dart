import 'package:flutter/material.dart';
import 'package:learnova/Models/Home_page/categorie.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/course_response.dart';
import 'package:learnova/features/HomePage/categories/categories_repo.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';

class HomeScreenState extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  int selectedCategoryIndex = 0; // 0 = All
  int currentNavIndex = 0; // شريط التنقل السفلي

  bool fetchingCourses = false;
  List<Course>? courses;
  String? coursesError;

  bool fetchingCategories = false;
  List<Category>? categories;

  // متغير للتأكد من اكتمال التحميل الأولي
  bool _initialized = false;
  bool get initialized => _initialized;

  bool _showCertificates = false;
  bool get showCertificates => _showCertificates;

  // ---------- الفئات ----------
  Future<void> fetchAllCategories() async {
    final repo = CategoriesRepo();
    fetchingCategories = true;
    notifyListeners();
    try {
      final response = await repo.getAllCategories();
      categories = response.data;
    } catch (error) {
      debugPrint("Error fetching categories: $error");
      categories = [];
    } finally {
      fetchingCategories = false;
      notifyListeners();
    }
  }

  // ---------- الكورسات ----------
  Future<void> fetchAllCourses() async {
    final repo = CoursesRepo();
    fetchingCourses = true;
    coursesError = null;
    notifyListeners();
    try {
      final response = await repo.getAllCourses();
      courses = response.data;
    } catch (error) {
      debugPrint('❌ خطأ في جلب الكورسات: $error');
      coursesError = error.toString();
      courses = [];
    } finally {
      fetchingCourses = false;
      notifyListeners();
    }
  }

  // ---------- تغيير التصنيف ----------
  void setCategory(int index) {
    if (selectedCategoryIndex == index) return;
    selectedCategoryIndex = index;
    notifyListeners();
    _loadCoursesForCurrentCategory();
  }

  Future<void> _loadCoursesForCurrentCategory() async {
    final repo = CoursesRepo();
    fetchingCourses = true;
    coursesError = null;
    notifyListeners();
    try {
      CourseResponse response;
      if (selectedCategoryIndex == 0 ||
          categories == null ||
          categories!.isEmpty) {
        response = await repo.getAllCourses();
      } else {
        final categoryId = categories![selectedCategoryIndex].id;
        response = await repo.getCoursesByCategory(categoryId);
      }
      courses = response.data;
    } catch (error) {
      debugPrint('❌ خطأ في جلب الكورسات للتصنيف: $error');
      coursesError = error.toString();
      courses = [];
    } finally {
      fetchingCourses = false;
      notifyListeners();
    }
  }

  // ---------- التحميل الأولي (يُستدعى مرة واحدة) ----------
  Future<void> initialLoad() async {
    if (_initialized) return; // تجنب التحميل المتكرر
    await fetchAllCategories();
    await _loadCoursesForCurrentCategory();
    _initialized = true;
    notifyListeners();
  }

  // ---------- شريط التنقل السفلي ----------
  void setNavIndex(int index) {
    if (index == 2) {
      _showCertificates = true;
    } else {
      _showCertificates = false;
      currentNavIndex = index;
    }
    notifyListeners();
  }

  void backToHome() {
    _showCertificates = false;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
