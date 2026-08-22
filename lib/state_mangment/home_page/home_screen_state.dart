import 'package:flutter/material.dart';
import 'dart:math';
import 'package:learnova/Models/Home_page/categorie.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/course_response.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/features/HomePage/categories/categories_repo.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
import 'package:learnova/features/HomePage/courses/review_repo.dart';
import 'package:learnova/widgets/loading_widget.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ استيراد الدالة

class HomeScreenState extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  final GlobalKey _searchKey = GlobalKey();
  final GlobalKey _filterKey = GlobalKey();
  final GlobalKey _categoryKey = GlobalKey();
  final GlobalKey _suggestedCoursesKey = GlobalKey();
  final GlobalKey _topRatedKey = GlobalKey();
  final GlobalKey _notificationKey = GlobalKey();
  final GlobalKey _downloadKey = GlobalKey();
  final GlobalKey _aiKey = GlobalKey();
  // تفاعلية ذكية
  String? _aiInsight;
  bool isLoadingInsight = false;
  // متغير اسم آخر درس
  String? _lastWatchedLessonTitle;
  String? get lastWatchedLessonTitle => _lastWatchedLessonTitle;
  String? get aiInsight => _aiInsight;
  static const String _homeTutorialShownKey = 'home_tutorial_shown';

  bool role = false;
  static Future<void> setHomeTutorialShown() async {
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(_homeTutorialShownKey, true);
  }

  static Future<bool> isHomeTutorialShown() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getBool(_homeTutorialShownKey) ?? false;
  }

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

  bool isGuestMode = false;

  List<Course>? randomCourses;

  List<Course>? suggestedCourses;
  bool fetchingSuggestedCourses = false;

  final Map<int, double> _suggestedCourseRatings = {};
  final Map<int, int> _suggestedCourseReviewCounts = {};

  Map<int, double> get suggestedCourseRatings => _suggestedCourseRatings;
  Map<int, int> get suggestedCourseReviewCounts => _suggestedCourseReviewCounts;

  List<Course>? topRatedCourses;
  bool fetchingTopRatedCourses = false;

  final Map<int, double> _topRatedCourseRatings = {};
  final Map<int, int> _topRatedCourseReviewCounts = {};

  Map<int, double> get topRatedCourseRatings => _topRatedCourseRatings;
  Map<int, int> get topRatedCourseReviewCounts => _topRatedCourseReviewCounts;

  /// حفظ آخر فيديو تمت مشاهدته وجلب المعلومة التفاعلية
  Future<void> saveLastWatchedVideo(String videoId) async {
    final video1 = await PrefHelper.getLastVideo1();
    final video2 = await PrefHelper.getLastVideo2();

    // نضع الفيديو الجديد في video1
    await PrefHelper.saveLastVideo1(videoId);

    // إذا كان video2 مختلفاً عن video1 أو فارغاً، نجلب المعلومة
    if (video1 == null || video2 == null || video1 != video2) {
      await fetchInsight();
    }

    // نجعل video2 = video1 بعد الطلب
    await PrefHelper.saveLastVideo2(videoId);
  }

  /// جلب المعلومة التفاعلية من الباك إند
  Future<void> fetchInsight() async {
    isLoadingInsight = true;
    notifyListeners();
    try {
      final api = ApiServices();
      final result = await api.get('student/lesson/progress/continue/');

      debugPrint('🔵 الرد الكامل من API: $result');

      _aiInsight = result?['data']?['ai_insight'] as String?;
      _lastWatchedLessonTitle = result?['data']?['lesson_title'] as String?;

      debugPrint('📖 آخر درس: $_lastWatchedLessonTitle');
      debugPrint('💡 الذكاء التفاعلي: $_aiInsight');
    } catch (e) {
      debugPrint('❌ خطأ في fetchInsight: $e');
      _aiInsight = null;
      _lastWatchedLessonTitle = null;
    } finally {
      isLoadingInsight = false;
      notifyListeners();
    }
  }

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

  // ✅ جلب الكورسات المقترحة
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

  void setGuestMode(bool value) {
    isGuestMode = value;
  }

  // ✅ التحميل الرئيسي مع ضمان المدة الأدنى
  Future<void> initialLoad() async {
    if (_initialized) return;

    if (!isGuestMode) {
      await changeCurrentRoleToStudent();
    }

    // ✅ قراءة الفيديوهات المحفوظة
    final v1 = await PrefHelper.getLastVideo1();
    final v2 = await PrefHelper.getLastVideo2();

    debugPrint('🟡 last_video_1 = $v1');
    debugPrint('🟡 last_video_2 = $v2');
    debugPrint('🟠 الفيديو تغير، جلب insight...');
    await fetchInsight();

    // نغلف كل عمليات التحميل بـ withMinimumLoading
    await withMinimumLoading(() async {
      if (isGuestMode) {
        await fetchAllCategories();
        await fetchAllCourses();
        if (courses != null && courses!.isNotEmpty) {
          final shuffled = [...courses!]..shuffle(Random());
          randomCourses = shuffled.take(5).toList();
          suggestedCourses = randomCourses;
          await _fetchRatingsForSuggestedCourses();
        }
        await fetchTopRatedCourses();
      } else {
        await fetchAllCategories();
        await _loadCoursesForCurrentCategory();
        await fetchSuggestedCourses();
        await fetchTopRatedCourses();
      }
    }());

    _initialized = true;
    notifyListeners();
  }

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

  /// تغيير الدور الحالي للمستخدم إلى Student
  Future<void> changeCurrentRoleToStudent() async {
    try {
      final api = ApiServices();

      final response = await api.post('change-current-role', {
        'role': 'student',
      });

      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
      debugPrint('🟢 Change current role response: $response');
    } catch (e) {
      debugPrint('❌ Failed to change current role to student: $e');
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
