import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:learnova/Models/Home_page/categorie.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/Models/courses/course_response.dart';
import 'package:learnova/features/HomePage/categories/categories_repo.dart';
import 'package:learnova/features/HomePage/courses/courses_repo.dart';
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

// 3. تعريف كلاس الـ UI
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // تم حذف initState لتجنب مشكلة الـ context

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // تم إضافة ..initialLoad() هنا
      create: (_) => HomeScreenState()..initialLoad(),
      child: Scaffold(
        backgroundColor: const Color(0xFFFBFBFF),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFBFBFF),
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
                    color: Colors.black,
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
            // 1. إذا كانت الفئات لا تزال قيد التحميل أو null ← مؤشر تحميل
            if (!state.initialized) {
              return const Center(child: CircularProgressIndicator());
            }

            // 2. تم تحميل الفئات ← عرض الواجهة الكاملة
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  const NameSection(),
                  const SizedBox(height: 20),
                  _buildSearchBar(state),
                  const SizedBox(height: 24),
                  _buildCategoryChips(state),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Recommended for you', 'Explore more'),
                  const SizedBox(height: 16),
                  _buildRecommendedList(
                    state,
                  ), // هنا يظهر مؤشر تحميل خاص بالكورسات
                  const SizedBox(height: 24),
                  _buildSectionHeader('Popular courses', null),
                  const SizedBox(height: 16),
                  _buildPopularCourseCard(),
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
                  // شهادة
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CertificatesScreen(),
                    ),
                  );
                } else {
                  state.setNavIndex(index);
                }
              },
              type: BottomNavigationBarType.fixed,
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
  Widget _buildSearchBar(HomeScreenState state) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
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
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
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
            color: Colors.white,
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
                // تحديث حقل البحث في الصفحة الرئيسية ليطابق ما تم إدخاله في الفلترة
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
  Widget _buildSectionHeader(String title, String? actionText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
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
  Widget _buildCategoryChips(HomeScreenState state) {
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
                            : Colors.white,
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
                              : Colors.grey.shade600,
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

  // ---------- كارد الكورس الشائع (ثابت) ----------
  Widget _buildPopularCourseCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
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
                const Text(
                  'Business Management Pro',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  '16 Lessons • Beginner',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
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
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '45k',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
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
