import 'package:flutter/material.dart';
import 'package:learnova/screens/AI/ai.dart';
import 'package:learnova/screens/Home/build_header.dart';
import 'package:learnova/screens/Home/name_section.dart';
import 'package:learnova/screens/course/course_details.dart';
import 'package:learnova/screens/course/general_download_screen.dart';
import 'package:learnova/state_mangment/AI/ai_state.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:learnova/widgets/course_card.dart';
import 'package:provider/provider.dart';
import 'package:learnova/theme/theme.dart';
import 'package:learnova/state_mangment/home_screen_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!1");
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      print('🔐 Using token: $token');
      if (mounted) {
        context.read<HomeScreenState>().fetchAllCategories();
        context.read<HomeScreenState>().fetchAllCourses(); // أضف هذا السطر
        context.read<HomeScreenState>().initialLoad();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // var readAuth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.download_done_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GeneralDownloadScreen(),
                ),
              );
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFBFBFF),
      body: Consumer<HomeScreenState>(
        builder: (context, state, child) {
          if (state.fetchingCategories &&
              (state.categories == null || state.categories!.isEmpty)) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BuildHeader(),
                const SizedBox(height: 24),

                NameSection(),
                const SizedBox(height: 20),

                // 3. شريط البحث (Search Bar)
                _buildSearchBar(state),
                const SizedBox(height: 24),

                // 5. رقاقات الفئات التفاعلية (Category Chips)
                _buildCategoryChips(state),
                const SizedBox(height: 24),

                // 6. قسم المقترحات لك (Recommended For You)
                _buildSectionHeader('Recommended for you', 'Explore more'),
                const SizedBox(height: 16),
                _buildRecommendedList(state),
                const SizedBox(height: 24),

                // 7. الدورات الشائعة (Popular Courses)
                _buildSectionHeader('Popular courses', null),
                const SizedBox(height: 16),
                _buildPopularCourseCard(),
                const SizedBox(height: 40), // مساحة إضافية للتمرير المريح
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // تم تعديل هذا الجزء: لا حاجة ل ChangeNotifierProvider لأنه تم إنشاؤه مسبقاً
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChangeNotifierProvider(
                create: (context) => AIState(),
                child: AI(),
              ),
            ),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.auto_awesome, color: Colors.white),
      ),

      // شريط التنقل السفلي (Bottom Navigation Bar)
      bottomNavigationBar: Consumer<HomeScreenState>(
        builder: (context, state, child) {
          return BottomNavigationBar(
            currentIndex: state.currentNavIndex,
            onTap: state.setNavIndex,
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
                icon: Icon(Icons.psychology_outlined),
                label: 'AI Tutor',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }

  // -----------------------------------------------------

  Widget _buildSearchBar(HomeScreenState state) {
    return Container(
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
    );
  }

  Widget _buildSectionHeader(String title, String? actionText) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween, // لإضافة مسافة بين العنوان والزر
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

  Widget _buildContinueLearningSection() {
    return Column(
      children: [
        _buildSectionHeader('Continue learning', 'View all'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.blur_on,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Intro to AI Design',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3EFFF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'In Progress',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'by Sarah Jenkins',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '65% Completed',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '8/12 Lessons',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 0.65,
                  minHeight: 6,
                  backgroundColor: Color(0xFFF0F0F0),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Resume Lesson',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniProgressCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Ethics 101',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  '4.9 • 2h 40m left',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: const LinearProgressIndicator(
                    value: 0.15,
                    minHeight: 4,
                    backgroundColor: Color(0xFFF0F0F0),
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(HomeScreenState state) {
    return SizedBox(
      height: 38,
      // تم إصلاح الخطأ هنا: استخدام state.fetchingCategories بدلاً من مقارنة دالة بـ true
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

  Widget _buildRecommendedList(HomeScreenState state) {
    if (state.fetchingCourses) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.coursesError != null) {
      return Center(child: Text('⚠️ ${state.coursesError}'));
    }

    if (state.courses == null || state.courses!.isEmpty) {
      return const Center(child: Text('لا توجد كورسات حالياً'));
    }

    final displayCourses = state.courses!.take(3).toList();

    return Column(
      children: displayCourses.map((course) {
        return GestureDetector(
          // ✅ أضف هذا
          onTap: () {
            // ✅ وهذا
            Navigator.push(
              // ✅ وهذا
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => CourseDetailsProvider(courseId: course.id),
                  child: const CourseDetailsScreen(),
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
            price:
                double.tryParse(course.price) ?? 0.0, // <-- غيّر هذا السطر فقط
            studentCount: 0,
            isSaved: false,
            onBookmarkTap: () {
              // منطق الحفظ لاحقاً
            },
          ),
        );
      }).toList(),
    );
  }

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
