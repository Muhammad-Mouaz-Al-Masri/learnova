import 'package:flutter/material.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/screens/Auth/log_in_screen.dart';
import 'package:learnova/screens/Home/explore_courses_screen.dart';
import 'package:learnova/screens/Home/my_courses_screen.dart';
import 'package:learnova/screens/Home/notifications_screen.dart';
import 'package:learnova/screens/Home/profile_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:learnova/widgets/suggested_course_card.dart';
import 'package:learnova/widgets/top_rated_course_card.dart';
import 'package:learnova/screens/course/general_download_screen.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:provider/provider.dart';

import 'package:learnova/screens/AI/ai.dart';
import 'package:learnova/screens/Home/certificates_screen.dart';
import 'package:learnova/screens/Home/filter_results_screen.dart';
import 'package:learnova/screens/Home/filter_screen.dart';
import 'package:learnova/screens/Home/name_section.dart';
import 'package:learnova/screens/course/course_details.dart';
import 'package:learnova/state_mangment/AI/ai_state.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:learnova/state_mangment/home_page/filter_screen_provider.dart';
import 'package:learnova/state_mangment/home_page/filter_results_provider.dart';
import 'package:learnova/theme/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool? _isGuest; // true إذا لم يوجد توكن (ضيف)، false إذا يوجد توكن (مسجل)
  bool _syncDialogShown = false;

  @override
  void initState() {
    super.initState();
    _loadGuestStatus();
  }

  // ✅ التحقق من وجود توكن عبر PrefHelper
  Future<void> _loadGuestStatus() async {
    final token = await PrefHelper.getToken();
    final isGuest = token == null || token.isEmpty || token == "null";
    if (mounted) {
      setState(() {
        _isGuest = isGuest;
      });
    }
  }

  // ✅ نافذة منبثقة بسيطة (بدون زر تحميل) تطلب تسجيل الدخول
  void _showGuestLoginDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Login Required'),
        content: const Text(
          'Please login to access this feature.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => LoginProvider(),
                    child: const LogInScreen(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // انتظر تحميل حالة الضيف
    if (_isGuest == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? backgroundColor;

    final downloadProvider = context.watch<DownloadManagerProvider>();

    if (downloadProvider.isSyncingProgress && !_syncDialogShown) {
      _syncDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSyncDialog(context);
      });
    }

    if (!downloadProvider.isSyncingProgress) {
      _syncDialogShown = false;
    }

    if (!downloadProvider.isOnline) {
      return const GeneralDownloadScreen();
    }

    return ChangeNotifierProvider(
      create: (_) => HomeScreenState()
        ..setGuestMode(_isGuest!) // تمرير الحالة المستنبطة من التوكن
        ..initialLoad(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: appBarBackground,
          elevation: 0,
          titleSpacing: 0,
          title: Text(
            '  Learnova',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          actions: [
            // زر التحميل
            IconButton(
              icon: const Icon(
                Icons.download_for_offline_rounded,
                color: AppTheme.primaryColor,
              ),
              onPressed: () {
                if (_isGuest!) {
                  _showGuestLoginDialog(context);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GeneralDownloadScreen(),
                    ),
                  );
                }
              },
            ),
            // زر الإشعارات
            Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_none_outlined,
                    color: textColor,
                    size: 26,
                  ),
                  onPressed: () {
                    if (_isGuest!) {
                      _showGuestLoginDialog(context);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    }
                  },
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Consumer<HomeScreenState>(
          builder: (context, state, child) {
            if (!state.initialized) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),

                  // إظهار NameSection فقط إذا كان المستخدم مسجلاً (ليس ضيفاً)
                  if (!state.isGuestMode) ...[
                    const NameSection(),
                    const SizedBox(height: 20),
                  ],

                  // ✅ شريط GUEST MODE يظهر فقط في وضع الضيف (لا يوجد توكن)
                  if (state.isGuestMode)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'GUEST MODE - You are browsing as a guest',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                  _buildSearchBar(
                    state,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),
                  const SizedBox(height: 24),

                  _buildCategoryChips(
                    state,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionHeader(
                    state.isGuestMode
                        ? 'Explore Courses'
                        : 'Recommended for you',
                    state.isGuestMode ? 'View All' : 'Explore more',
                    textColor,
                    onActionTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExploreCoursesScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildSuggestedCoursesList(state),
                  const SizedBox(height: 24),

                  _buildSectionHeader('Top Rated Courses', null, textColor),
                  const SizedBox(height: 16),

                  _buildTopRatedCoursesList(state),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
        floatingActionButton: _isGuest!
            ? null // إخفاء زر AI في وضع الضيف
            : FloatingActionButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => AIState(
                        currentUserId: context
                            .read<AuthProvider>()
                            .userModel!
                            .id,
                      ),
                      child: AI(
                        currentUserId: context
                            .read<AuthProvider>()
                            .userModel!
                            .id,
                      ),
                    ),
                  ),
                ),
                backgroundColor: AppTheme.primaryColor,
                shape: const CircleBorder(),
                child: const Icon(Icons.auto_awesome, color: Colors.white),
              ),
        bottomNavigationBar: Consumer<HomeScreenState>(
          builder: (context, state, child) {
            return BottomNavigationBar(
              currentIndex: state.currentNavIndex,
              onTap: (index) {
                // تبويب Home (index 0) يبقى دون قيود
                if (index == 0) {
                  state.setNavIndex(index);
                  return;
                }

                // باقي التبويبات تتطلب تسجيل الدخول إذا كان ضيفاً
                if (_isGuest!) {
                  _showGuestLoginDialog(context);
                  return;
                }

                // للمستخدم المسجل
                if (index == 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyCoursesScreen()),
                  );
                } else if (index == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CertificatesScreen(),
                    ),
                  );
                } else if (index == 3) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                }
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: backgroundColor,
              selectedItemColor: AppTheme.primaryColor,
              unselectedItemColor: Colors.grey.shade400,
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_filled),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.school_outlined),
                  label: 'Learning',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.workspace_premium),
                  label: 'Certificates',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------- نافذة المزامنة (بدون تغيير) ----------
  void _showSyncDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Consumer<DownloadManagerProvider>(
          builder: (context, provider, child) {
            if (!provider.isSyncingProgress) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Sync Completed'),
                  ],
                ),
                content: const Text(
                  'Your offline progress has been saved successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                actions: [
                  Center(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              );
            }
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.sync, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Syncing Progress'),
                ],
              ),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Saving your offline progress...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------- دوال مساعدة (بدون تغيير) ----------
  Widget _buildSearchBar(
    HomeScreenState state,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.04),
                  spreadRadius: 4,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: state.searchController,
              decoration: InputDecoration(
                hintText: 'Search for courses...',
                hintStyle: TextStyle(color: secondaryTextColor, fontSize: 15),
                prefixIcon: Icon(Icons.search, color: secondaryTextColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.04),
                spreadRadius: 4,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.filter_list, color: AppTheme.primaryColor),
            onPressed: () async {
              final searchText = state.searchController.text.trim();
              final filters = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => FilterProvider()
                      ..setSearchQuery(searchText)
                      ..setCategories(state.categories ?? []),
                    child: FilterScreen(searchQuery: searchText),
                  ),
                ),
              );
              if (filters != null && mounted) {
                if (filters.containsKey('search')) {
                  state.searchController.text = filters['search'];
                } else {
                  state.searchController.clear();
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => FilterResultsProvider(filters: filters),
                      child: const FilterResultsScreen(),
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    String title,
    String? actionText,
    Color textColor, {
    VoidCallback? onActionTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionText != null)
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionText,
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryChips(
    HomeScreenState state,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return SizedBox(
      height: 38,
      child: state.fetchingCategories
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: state.categories?.length ?? 0,
              itemBuilder: (context, index) {
                final isSelected = state.selectedCategoryIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () => state.setCategory(index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryColor : cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Text(
                        state.categories![index].name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : secondaryTextColor,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSuggestedCoursesList(HomeScreenState state) {
    if (state.fetchingSuggestedCourses) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.suggestedCourses == null || state.suggestedCourses!.isEmpty) {
      return Container(
        height: 120,
        alignment: Alignment.center,
        child: Text(
          'No suggested courses',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.suggestedCourses!.length,
        itemBuilder: (context, index) {
          final course = state.suggestedCourses![index];
          final rating = state.getSuggestedCourseRating(course.id);
          final reviewCount = state.getSuggestedCourseReviewCount(course.id);
          return SuggestedCourseCard(
            course: course,
            rating: rating,
            reviewCount: reviewCount,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => CourseDetailsProvider(courseId: course.id),
                    child: CourseDetailsScreen(courseId: course.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTopRatedCoursesList(HomeScreenState state) {
    if (state.fetchingTopRatedCourses) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.topRatedCourses == null || state.topRatedCourses!.isEmpty) {
      return Center(
        child: Text(
          'No top rated courses',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return Column(
      children: state.topRatedCourses!.map((course) {
        final rating = state.getTopRatedCourseRating(course.id);
        final reviewCount = state.getTopRatedCourseReviewCount(course.id);
        return TopRatedCourseCard(
          course: course,
          rating: rating,
          reviewCount: reviewCount,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => CourseDetailsProvider(courseId: course.id),
                  child: CourseDetailsScreen(courseId: course.id),
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
