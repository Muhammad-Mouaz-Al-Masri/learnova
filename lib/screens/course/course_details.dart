import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/lesson_model.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/screens/course/purchase_screen.dart';
import 'package:learnova/screens/course/review_and_rate_screen.dart';
import 'package:learnova/screens/course/video_screen.dart';
import 'package:learnova/screens/course/quiz_list_screen.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:provider/provider.dart';

class CourseDetailsScreen extends StatelessWidget {
  final int courseId;

  const CourseDetailsScreen({super.key, required this.courseId});

  static const Color primaryPurple = Color(0xFF6C28E7);

  @override
  Widget build(BuildContext context) {
    // ✅ نحصل على ألوان الثيم الحالية
    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? backgroundColor;

    return ChangeNotifierProvider(
      create: (_) => CourseDetailsProvider(courseId: courseId),
      child: Consumer<CourseDetailsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Scaffold(
              backgroundColor: backgroundColor,
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          if (provider.error != null) {
            return Scaffold(
              backgroundColor: backgroundColor,
              body: Center(
                child: Text(
                  'Error: ${provider.error}',
                  style: TextStyle(color: textColor),
                ),
              ),
            );
          }
          final course = provider.course;
          if (course == null) {
            return Scaffold(
              backgroundColor: backgroundColor,
              body: Center(
                child: Text(
                  'No course data',
                  style: TextStyle(color: textColor),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: backgroundColor,
            appBar: AppBar(
              backgroundColor: appBarBackground,
              elevation: 0,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: theme.appBarTheme.iconTheme?.color ?? Colors.black,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Learnova',
                style:
                    theme.appBarTheme.titleTextStyle ??
                    TextStyle(
                      color: primaryPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.star_border, color: primaryPurple),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewAndRateScreen(
                          courseId: course.id,
                          isEnrolled: course.isEnrolled,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // صورة الكورس
                  Stack(
                    children: [
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: Colors.grey[300],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: course.teacher.avatarUrl.isNotEmpty
                              ? Image.network(
                                  course.teacher.avatarUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.image,
                                        size: 80,
                                        color: textColor,
                                      ),
                                )
                              : Icon(Icons.image, size: 80, color: textColor),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: primaryPurple.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            course.status.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // العنوان
                  Text(
                    course.title,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: textColor, // ✅ نص ديناميكي
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // المدرس + Enrolled
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundImage: course.teacher.avatarUrl.isNotEmpty
                            ? NetworkImage(course.teacher.avatarUrl)
                            : null,
                        child: course.teacher.avatarUrl.isEmpty
                            ? Icon(Icons.person, color: textColor)
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        course.teacher.fullName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: secondaryTextColor, // ✅ لون رمادي ديناميكي
                        ),
                      ),
                      const Spacer(),
                      if (course.isEnrolled) ...[
                        Text('•', style: TextStyle(color: secondaryTextColor)),
                        const SizedBox(width: 8),
                        const Text(
                          'Enrolled',
                          style: TextStyle(
                            color: primaryPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),

                  // السعر + زر Enroll
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LIFETIME ACCESS',
                            style: TextStyle(
                              color: secondaryTextColor,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            '\$${course.price.toString()}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryPurple,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: course.isEnrolled
                            ? null
                            : () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PurchaseScreen(courseId: course.id),
                                  ),
                                );
                                if (result == true && context.mounted) {
                                  context
                                      .read<CourseDetailsProvider>()
                                      .loadCourse();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: course.isEnrolled
                              ? Colors.grey
                              : primaryPurple,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          course.isEnrolled ? 'Enrolled' : 'Enroll Now',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // الإحصائيات
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          Icons.star,
                          provider.averageRating > 0
                              ? provider.averageRating.toStringAsFixed(1)
                              : '0.0',
                          'Rating',
                          cardColor,
                          textColor,
                          secondaryTextColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          Icons.people,
                          provider.totalReviews > 0
                              ? '${provider.totalReviews}'
                              : '0',
                          'Students',
                          cardColor,
                          textColor,
                          secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // نظرة عامة
                  Text(
                    'Course Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.description,
                    style: TextStyle(
                      color: secondaryTextColor,
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // المنهج
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Curriculum',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${provider.sections.length} Sections',
                        style: const TextStyle(
                          color: primaryPurple,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (provider.sections.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No sections available for this course yet.',
                        style: TextStyle(color: secondaryTextColor),
                      ),
                    ),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: provider.sections.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final section = provider.sections[index];
                      return _buildSectionTile(
                        ctx,
                        section,
                        course.isEnrolled,
                        cardColor,
                        textColor,
                        secondaryTextColor,
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  // شهادة إتمام
                  Text(
                    'Professional Certification',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: cardColor, // ✅ بدلاً من Colors.grey[200]
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.workspace_premium,
                          size: 48,
                          color: primaryPurple.withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Complete all lessons to unlock',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ✅ تعديل توقيع _buildStatCard لتمرير الألوان
  Widget _buildStatCard(
    IconData icon,
    String title,
    String subtitle,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: primaryPurple, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(color: secondaryTextColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ✅ تمرير الألوان إلى _buildSectionTile و _buildLessonTile
  Widget _buildSectionTile(
    BuildContext context,
    SectionModel section,
    bool isEnrolled,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200), // يمكن جعلها ديناميكية
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        title: Text(
          'Section ${section.order}: ${section.title}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: textColor,
          ),
        ),
        subtitle: Text(
          '${section.lessons.length} Lessons',
          style: TextStyle(color: secondaryTextColor, fontSize: 13),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple[50],
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.folder_outlined, color: primaryPurple),
        ),
        children: [
          ...section.lessons.map(
            (lesson) => _buildLessonTile(
              context,
              lesson,
              isEnrolled,
              textColor,
              secondaryTextColor,
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.only(left: 56, right: 16),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.quiz_outlined,
                color: Colors.orange,
                size: 22,
              ),
            ),
            title: Text(
              'Quizzes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            subtitle: Text(
              'Test your knowledge',
              style: TextStyle(fontSize: 12, color: secondaryTextColor),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: isEnrolled
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizListScreen(
                          sectionId: section.id,
                          sectionTitle: section.title,
                          courseId: courseId,
                        ),
                      ),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTile(
    BuildContext context,
    LessonModel lesson,
    bool isEnrolled,
    Color textColor,
    Color secondaryTextColor,
  ) {
    final firstContent = lesson.lessonContents.isNotEmpty
        ? lesson.lessonContents.first
        : null;
    final String? duration = firstContent?.duration != null
        ? '${firstContent!.duration} min'
        : null;
    final bool hasVideo = lesson.lessonContents.any((c) => c.type == 'video');

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 56, right: 16),
      leading: Icon(
        hasVideo ? Icons.play_circle_outline : Icons.article_outlined,
        color: primaryPurple,
      ),
      title: Text(
        lesson.title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      subtitle: duration != null
          ? Text(
              duration,
              style: TextStyle(fontSize: 12, color: secondaryTextColor),
            )
          : null,
      trailing: !isEnrolled
          ? Icon(Icons.lock, color: secondaryTextColor, size: 18)
          : null,
      onTap: isEnrolled
          ? () {
              if (hasVideo) {
                final videoContent = lesson.lessonContents.firstWhere(
                  (c) => c.type == 'video',
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoScreen(
                      contentId: videoContent.id,
                      playbackUrl: videoContent.playbackUrl!,
                      lessonTitle: lesson.title,
                      lessonId: lesson.id,
                    ),
                  ),
                );
              }
            }
          : null,
    );
  }
}
