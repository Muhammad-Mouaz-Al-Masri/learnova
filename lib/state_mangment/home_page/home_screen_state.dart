import 'package:flutter/material.dart';
import 'dart:math'; // ✅ لخلط الكورسات عشوائياً
import 'package:learnova/Models/Home_page/categorie.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/course_response.dart';
import 'package:learnova/features/HomePage/categories/categories_repo.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
import 'package:learnova/features/HomePage/courses/review_repo.dart';

class HomeScreenState extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  int selectedCategoryIndex = 0;
  int currentNavIndex = 0;

  bool fetchingCourses = false;
  List<Course>? courses;
  String? coursesError;

  bool fetchingCategories = false;
  List<Category>? categories;

  bool _initialized = false;
  bool get initialized => _initialized;

  bool _showCertificates = false;
  bool get showCertificates => _showCertificates;

  // ✅ وضع الضيف
  bool isGuestMode = false;

  // ✅ قائمة الكورسات العشوائية (للوضع الضيف)
  List<Course>? randomCourses;

  // ✅ متغيرات الكورسات المقترحة
  List<Course>? suggestedCourses;
  bool fetchingSuggestedCourses = false;

  // ✅ خرائط التقييمات للكورسات المقترحة
  final Map<int, double> _suggestedCourseRatings = {};
  final Map<int, int> _suggestedCourseReviewCounts = {};

  Map<int, double> get suggestedCourseRatings => _suggestedCourseRatings;
  Map<int, int> get suggestedCourseReviewCounts => _suggestedCourseReviewCounts;

  // ✅ متغيرات الكورسات الأعلى تقييماً
  List<Course>? topRatedCourses;
  bool fetchingTopRatedCourses = false;

  final Map<int, double> _topRatedCourseRatings = {};
  final Map<int, int> _topRatedCourseReviewCounts = {};

  Map<int, double> get topRatedCourseRatings => _topRatedCourseRatings;
  Map<int, int> get topRatedCourseReviewCounts => _topRatedCourseReviewCounts;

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

  // ✅ جلب الكورسات المقترحة (للمستخدم المسجل)
  Future<void> fetchSuggestedCourses() async {
    final repo = CoursesRepo();
    fetchingSuggestedCourses = true;
    notifyListeners();
    try {
      suggestedCourses = await repo.getSuggestedCourses();
      await _fetchRatingsForSuggestedCourses();
    } catch (error) {
      debugPrint('❌ خطأ في جلب الكورسات المقترحة: $error');
      suggestedCourses = [];
    } finally {
      fetchingSuggestedCourses = false;
      notifyListeners();
    }
  }

  // ✅ جلب التقييمات للكورسات المقترحة
  Future<void> _fetchRatingsForSuggestedCourses() async {
    if (suggestedCourses == null || suggestedCourses!.isEmpty) return;

    final reviewRepo = ReviewRepo();
    for (var course in suggestedCourses!) {
      try {
        final reviews = await reviewRepo.getCourseReviews(course.id);
        if (reviews.isNotEmpty) {
          double sum = 0;
          for (var review in reviews) {
            sum += review.rating;
          }
          _suggestedCourseRatings[course.id] = sum / reviews.length;
          _suggestedCourseReviewCounts[course.id] = reviews.length;
        } else {
          _suggestedCourseRatings[course.id] = 0.0;
          _suggestedCourseReviewCounts[course.id] = 0;
        }
      } catch (e) {
        debugPrint(
          'Failed to fetch rating for suggested course ${course.id}: $e',
        );
        _suggestedCourseRatings[course.id] = 0.0;
        _suggestedCourseReviewCounts[course.id] = 0;
      }
    }
    notifyListeners();
  }

  double getSuggestedCourseRating(int courseId) =>
      _suggestedCourseRatings[courseId] ?? 0.0;

  int getSuggestedCourseReviewCount(int courseId) =>
      _suggestedCourseReviewCounts[courseId] ?? 0;

  // ✅ جلب الكورسات الأعلى تقييماً
  Future<void> fetchTopRatedCourses() async {
    final repo = CoursesRepo();
    fetchingTopRatedCourses = true;
    notifyListeners();
    try {
      topRatedCourses = await repo.getTopRatedCourses();
      await _fetchRatingsForTopRatedCourses();
    } catch (error) {
      debugPrint('❌ خطأ في جلب الكورسات الأعلى تقييماً: $error');
      topRatedCourses = [];
    } finally {
      fetchingTopRatedCourses = false;
      notifyListeners();
    }
  }

  Future<void> _fetchRatingsForTopRatedCourses() async {
    if (topRatedCourses == null || topRatedCourses!.isEmpty) return;

    final reviewRepo = ReviewRepo();
    for (var course in topRatedCourses!) {
      try {
        final reviews = await reviewRepo.getCourseReviews(course.id);
        if (reviews.isNotEmpty) {
          double sum = 0;
          for (var review in reviews) {
            sum += review.rating;
          }
          _topRatedCourseRatings[course.id] = sum / reviews.length;
          _topRatedCourseReviewCounts[course.id] = reviews.length;
        } else {
          _topRatedCourseRatings[course.id] = 0.0;
          _topRatedCourseReviewCounts[course.id] = 0;
        }
      } catch (e) {
        debugPrint(
          'Failed to fetch rating for top rated course ${course.id}: $e',
        );
        _topRatedCourseRatings[course.id] = 0.0;
        _topRatedCourseReviewCounts[course.id] = 0;
      }
    }
    notifyListeners();
  }

  double getTopRatedCourseRating(int courseId) =>
      _topRatedCourseRatings[courseId] ?? 0.0;

  int getTopRatedCourseReviewCount(int courseId) =>
      _topRatedCourseReviewCounts[courseId] ?? 0;

  // ✅ إعداد وضع الضيف
  void setGuestMode(bool value) {
    isGuestMode = value;
  }

  // ✅ تحميل البيانات حسب الوضع
  Future<void> initialLoad() async {
    if (_initialized) return;

    if (isGuestMode) {
      // تحميل بيانات الضيف
      await fetchAllCategories();
      await fetchAllCourses();
      // خلط الكورسات عشوائياً للقائمة المقترحة
      if (courses != null && courses!.isNotEmpty) {
        final shuffled = [...courses!]..shuffle(Random());
        // نأخذ أول 5 كورسات عشوائية للعرض الأفقي
        randomCourses = shuffled.take(5).toList();
        // نستبدل suggestedCourses بالعشوائية (لأن واجهة الضيف ستستخدم نفس القسم)
        suggestedCourses = randomCourses;
        // نملأ التقييمات (اختياري)
        await _fetchRatingsForSuggestedCourses();
      }
      await fetchTopRatedCourses();
    } else {
      // تحميل بيانات المستخدم المسجل
      await fetchAllCategories();
      await _loadCoursesForCurrentCategory();
      await fetchSuggestedCourses();
      await fetchTopRatedCourses();
    }

    _initialized = true;
    notifyListeners();
  }

  // ... باقي الدوال (setNavIndex, backToHome, dispose)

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
