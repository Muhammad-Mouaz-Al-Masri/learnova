import 'package:flutter/material.dart';
import 'package:learnova/screens/Home/profile_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:provider/provider.dart';

import 'package:learnova/screens/AI/ai.dart';
import 'package:learnova/screens/Home/certificates_screen.dart';
import 'package:learnova/screens/Home/filter_results_screen.dart';
import 'package:learnova/screens/Home/filter_screen.dart';
import 'package:learnova/screens/Home/name_section.dart';
import 'package:learnova/screens/course/course_details.dart';
import 'package:learnova/screens/course/general_download_screen.dart';
import 'package:learnova/state_mangment/AI/ai_state.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:learnova/state_mangment/home_page/filter_screen_provider.dart';
import 'package:learnova/state_mangment/home_page/filter_results_provider.dart';
import 'package:learnova/widgets/course_card.dart';
import 'package:learnova/theme/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    // ✅ الحصول على ألوان الثيم الحالية
    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? backgroundColor;

    return ChangeNotifierProvider(
      create: (_) => HomeScreenState()..initialLoad(),
      child: Scaffold(
        backgroundColor: backgroundColor, // ✅ خلفية ديناميكية
        appBar: AppBar(
          backgroundColor: appBarBackground, // ✅ خلفية شريط علوي ديناميكية
          elevation: 0,
          titleSpacing: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.school,
                color: AppTheme.primaryColor,
                size: 24,
              ),
            ),
          ),
          title: Text(
            'Learnova',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.download_for_offline_rounded,
                color: AppTheme.primaryColor,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GeneralDownloadScreen(),
                ),
              ),
            ),
            Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_none_outlined,
                    color: textColor, // ✅ أيقونة ديناميكية
                    size: 26,
                  ),
                  onPressed: () {},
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
                  const NameSection(), // ⚠️ يجب تعديل هذا الملف أيضاً بنفس الطريقة
                  const SizedBox(height: 20),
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
                    'Recommended for you',
                    'Explore more',
                    textColor,
                  ),
                  const SizedBox(height: 16),
                  _buildRecommendedList(state),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Popular courses', null, textColor),
                  const SizedBox(height: 16),
                  _buildPopularCourseCard(
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ChangeNotifierProvider(create: (_) => AIState(), child: AI()),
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
                if (index == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CertificatesScreen(),
                    ),
                  );
                }

                if (index == 3) {
                  final auth = context.read<AuthProvider>();
                  print(auth.userModel.id);
                  print(auth.userModel.id);
                  print(auth.userModel.id);
                  print(auth.userModel.id);

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                } else {
                  state.setNavIndex(index);
                }
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: backgroundColor, // ✅ خلفية شريط التنقل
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

  // ---------- شريط البحث + زر الفلترة ----------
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
              color: cardColor, // ✅ بطاقة ديناميكية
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
            color: cardColor, // ✅ بطاقة ديناميكية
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

  // ---------- عنوان قسم ----------
  Widget _buildSectionHeader(
    String title,
    String? actionText,
    Color textColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textColor, // ✅ نص ديناميكي
          ),
        ),
        if (actionText != null)
          GestureDetector(
            onTap: () {},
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

  // ---------- شرائح الفئات ----------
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
                        color: isSelected
                            ? AppTheme.primaryColor
                            : cardColor, // ✅ بطاقة ديناميكية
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
                          color: isSelected
                              ? Colors.white
                              : secondaryTextColor, // ✅ نص ديناميكي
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

  // ---------- قائمة الكورسات المقترحة ----------
  Widget _buildRecommendedList(HomeScreenState state) {
    if (state.fetchingCourses || state.courses == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.courses!.isEmpty) {
      return const Center(child: Text('لا توجد كورسات حالياً'));
    }

    final displayCourses = state.courses!.take(3).toList();

    return Column(
      children: displayCourses.map((course) {
        return GestureDetector(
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
          child: CourseCard(
            imageUrl: course.teacher.avatarUrl.isNotEmpty
                ? course.teacher.avatarUrl
                : 'https://via.placeholder.com/640x480',
            rating: 0.0,
            title: course.title,
            instructor: course.teacher.fullName,
            price: double.tryParse(course.price) ?? 0.0,
            studentCount: 0,
            isSaved: false,
            onBookmarkTap: () {},
          ),
        );
      }).toList(),
    );
  }

  // ---------- كارد الكورس الشائع ----------
  Widget _buildPopularCourseCard(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor, // ✅ بطاقة ديناميكية
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.business_center_outlined,
              color: Colors.grey,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Business Management Pro',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '16 Lessons • Beginner',
                  style: TextStyle(color: secondaryTextColor, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '€89.00',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 14,
                    color: secondaryTextColor,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '45k',
                    style: TextStyle(color: secondaryTextColor, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
