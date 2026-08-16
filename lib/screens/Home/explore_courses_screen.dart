import 'package:flutter/material.dart';
import 'package:learnova/screens/Home/filter_screen.dart';
import 'package:learnova/screens/course/course_details.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:learnova/state_mangment/home_page/explore_courses_provider.dart';
import 'package:learnova/state_mangment/home_page/filter_screen_provider.dart';
import 'package:learnova/widgets/course_card.dart';
import 'package:provider/provider.dart';

class ExploreCoursesScreen extends StatelessWidget {
  const ExploreCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    return ChangeNotifierProvider(
      create: (_) => ExploreCoursesProvider()..fetchAllCourses(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Explore Courses',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.filter_list, color: primaryColor),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => FilterProvider()..setCategories([]),
                      child: const FilterScreen(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Consumer<ExploreCoursesProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return Center(
                child: CircularProgressIndicator(color: primaryColor),
              );
            }

            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Error: ${provider.error}',
                      style: TextStyle(color: textColor),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.fetchAllCourses(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (provider.courses.isEmpty) {
              return Center(
                child: Text(
                  'No courses available',
                  style: TextStyle(fontSize: 16, color: secondaryTextColor),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.courses.length,
              itemBuilder: (context, index) {
                final course = provider.courses[index];
                // ✅ الحصول على التقييم من الـ Provider
                final rating = provider.getCourseRating(course.id);
                final reviewCount = provider.getCourseReviewCount(course.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider(
                            create: (_) =>
                                CourseDetailsProvider(courseId: course.id),
                            child: CourseDetailsScreen(courseId: course.id),
                          ),
                        ),
                      );
                    },
                    child: CourseCard(
                      imageUrl: course.teacher.avatarUrl.isNotEmpty
                          ? course.teacher.avatarUrl
                          : 'https://via.placeholder.com/640x480',
                      rating: rating, // ✅ استخدام التقييم من الـ Provider
                      title: course.title,
                      instructor: course.teacher.fullName,
                      price: double.tryParse(course.price) ?? 0.0,
                      studentCount: reviewCount, // ✅ عدد التقييمات
                      isSaved: false,
                      onBookmarkTap: () {},
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
