import 'package:easy_localization/easy_localization.dart';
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
import 'package:learnova/widgets/loading_widget.dart';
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
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool? _isGuest;
  bool _syncDialogShown = false;

  bool _tutorialChecked = false;

  final GlobalKey _searchKey = GlobalKey();
  final GlobalKey _filterKey = GlobalKey();
  final GlobalKey _suggestedCoursesKey = GlobalKey();
  final GlobalKey _topRatedKey = GlobalKey();
  final GlobalKey _notificationKey = GlobalKey();
  final GlobalKey _downloadKey = GlobalKey();
  final GlobalKey _aiKey = GlobalKey();
  @override
  void initState() {
    super.initState();
    _loadGuestStatus();
  }

  Future<void> _checkAndShowHomeTutorial() async {
    if (_tutorialChecked) return;

    _tutorialChecked = true;

    final shown = await PrefHelper.isHomeTutorialShown();

    if (shown || !mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showHomeTutorial();
      }
    });
  }

  void _showHomeTutorial() {
    final targets = [
      TargetFocus(
        identify: 'search',
        keyTarget: _searchKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            child: const Text(
              'Search for courses here.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'filter',
        keyTarget: _filterKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            child: const Text(
              'Use filters to find exactly the courses you need.',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'topRated',
        keyTarget: _topRatedKey,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            child: const Text(
              'Discover the highest-rated courses here.',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'notifications',
        keyTarget: _notificationKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            child: const Text(
              'Check your notifications here.',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'downloads',
        keyTarget: _downloadKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            child: const Text(
              'Access your downloaded courses here.',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ),
        ],
      ),

      TargetFocus(
        identify: 'ai',
        keyTarget: _aiKey,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            child: const Text(
              'Ask AI for help with your learning.',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ),
        ],
      ),
    ];

    final tutorial = TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.8,
      textSkip: 'SKIP',
      paddingFocus: 8,

      onFinish: () {
        PrefHelper.setHomeTutorialShown();
      },

      onSkip: () {
        PrefHelper.setHomeTutorialShown();
        return true;
      },
    );

    tutorial.show(context: context);
  }

  Future<void> _loadGuestStatus() async {
    final token = await PrefHelper.getToken();
    final isGuest = token == null || token.isEmpty || token == "null";
    if (mounted) {
      setState(() {
        _isGuest = isGuest;
      });
    }
  }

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
    if (_isGuest == null) {
      return const Scaffold(body: LoadingWidget());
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
        ..setGuestMode(_isGuest!)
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
            IconButton(
              key: _downloadKey,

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
            Stack(
              children: [
                IconButton(
                  key: _notificationKey,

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
              return const Scaffold(body: LoadingWidget());
            }
            _checkAndShowHomeTutorial();
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  if (!state.isGuestMode) ...[
                    const NameSection(),
                    const SizedBox(height: 20),
                  ],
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
                          Text(
                            'guest_mode'.tr(),
                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (state.aiInsight != null &&
                      state.aiInsight!.isNotEmpty &&
                      state.lastWatchedLessonTitle != null) ...[
                    const SizedBox(height: 24),
                    _buildInsightCard(
                      state.lastWatchedLessonTitle!,
                      state.aiInsight!,
                    ),
                  ],
                  SizedBox(height: 10),
                  KeyedSubtree(
                    key: _searchKey,
                    child: _buildSearchBar(
                      state,
                      cardColor,
                      textColor,
                      secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionHeader(
                    state.isGuestMode
                        ? 'explore_courses'.tr()
                        : 'recommended_for_you'.tr(),
                    state.isGuestMode ? 'view_all'.tr() : 'explore_more'.tr(),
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
                  KeyedSubtree(
                    key: _suggestedCoursesKey,
                    child: _buildSuggestedCoursesList(state),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    'top_rated_courses'.tr(),
                    null,
                    textColor,
                  ),
                  const SizedBox(height: 16),
                  KeyedSubtree(
                    key: _topRatedKey,
                    child: _buildTopRatedCoursesList(state),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
        floatingActionButton: _isGuest!
            ? null
            : FloatingActionButton(
                key: _aiKey,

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
                // إذا كان التبويب هو نفسه الحالي، لا نفعل شيئاً
                if (index == state.currentNavIndex) return;

                // التبويب Home (index 0) - نغير المؤشر فقط بدون تحميل
                if (index == 0) {
                  state.setNavIndex(index);
                  return;
                }

                // إذا كان الضيف، نظهر نافذة تسجيل الدخول
                if (_isGuest!) {
                  _showGuestLoginDialog(context);
                  return;
                }

                // ✅ الانتقال مباشرة إلى الشاشة المطلوبة بدون عرض شاشة تحميل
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
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_filled),
                  label: 'home'.tr(),
                ),

                BottomNavigationBarItem(
                  icon: const Icon(Icons.school_outlined),
                  label: 'learning'.tr(),
                ),

                BottomNavigationBarItem(
                  icon: const Icon(Icons.workspace_premium),
                  label: 'certificates'.tr(),
                ),

                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  label: 'profile'.tr(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------- نافذة المزامنة ----------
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
            height: 56,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.primaryColor.withOpacity(0.25),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: state.searchController,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'search_courses'.tr(),
                hintStyle: TextStyle(color: secondaryTextColor, fontSize: 15),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppTheme.primaryColor,
                  size: 25,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: AppTheme.primaryColor.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 8,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            key: _filterKey,
            icon: const Icon(
              Icons.tune_rounded,
              color: AppTheme.primaryColor,
              size: 24,
            ),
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

  Widget _buildInsightCard(String lessonTitle, String insight) {
    final theme = Theme.of(context);

    final titleColor = theme.brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;

    final insightColor = theme.brightness == Brightness.dark
        ? Colors.white70
        : Colors.black87;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tips_and_updates,
                color: AppTheme.primaryColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'After you have watched ($lessonTitle) did you know ?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            insight,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: insightColor,
              height: 1.4,
            ),
          ),
        ],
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
        child: Text('no_suggested_courses'.tr()),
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
