// lib/screens/course/course_details.dart
import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/lesson_model.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/screens/course/review_and_rate_screen.dart';
import 'package:learnova/screens/course/video_screen.dart';
import 'package:learnova/screens/course/quiz_list_screen.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:provider/provider.dart';

class CourseDetailsScreen extends StatelessWidget {
  final int courseId;

  const CourseDetailsScreen({super.key, required this.courseId});

  static const Color primaryPurple = Color(0xFF6C28E7);
  static const Color lightBg = Color(0xFFFAF7FF);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CourseDetailsProvider(courseId: courseId),
      child: Consumer<CourseDetailsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (provider.error != null) {
            return Scaffold(
              body: Center(child: Text('Error: ${provider.error}')),
            );
          }
          final course = provider.course;
          if (course == null) {
            return const Scaffold(body: Center(child: Text('No course data')));
          }

          return Scaffold(
            backgroundColor: lightBg,
            appBar: AppBar(
              backgroundColor: lightBg,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                'Learnova',
                style: TextStyle(
                  color: primaryPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.star_border, color: primaryPurple),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ReviewAndRateScreen(courseId: course.id),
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
                  // صورة الكورس (مع معالجة خطأ التحميل)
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
                                      const Icon(Icons.image, size: 80),
                                )
                              : const Icon(Icons.image, size: 80),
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
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // المدرس + Enrolled (بدون onBackgroundImageError)
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundImage: course.teacher.avatarUrl.isNotEmpty
                            ? NetworkImage(course.teacher.avatarUrl)
                            : null,
                        child: course.teacher.avatarUrl.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        course.teacher.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      const Text('•', style: TextStyle(color: Colors.grey)),
                      const SizedBox(width: 8),
                      const Text(
                        'Enrolled',
                        style: TextStyle(
                          color: primaryPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // السعر + زر Enroll Now
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LIFETIME ACCESS',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            '\$${course.price.toString()}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryPurple,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryPurple,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Enroll Now',
                          style: TextStyle(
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
                        child: _buildStatCard(Icons.star, '4.9', 'Rating'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          Icons.people,
                          '15.4k',
                          'Students',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFullWidthStatCard(
                    Icons.access_time_filled,
                    '${course.startDate} - ${course.endDate}',
                    'Duration',
                  ),
                  const SizedBox(height: 28),

                  // نظرة عامة
                  const Text(
                    'Course Overview',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.description,
                    style: TextStyle(
                      color: Colors.grey[700],
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // المنهج
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Curriculum',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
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

                  // عرض الأقسام أو رسالة عند الغياب
                  if (provider.sections.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No sections available for this course yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: provider.sections.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final section = provider.sections[index];
                      return _buildSectionTile(ctx, section);
                    },
                  ),
                  const SizedBox(height: 28),

                  // شهادة إتمام الكورس
                  const Text(
                    'Professional Certification',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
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
                        const Text(
                          'Complete all lessons to unlock',
                          style: TextStyle(
                            color: Colors.black54,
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

  // الدوال المساعدة
  Widget _buildStatCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: primaryPurple, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFullWidthStatCard(IconData icon, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: primaryPurple, size: 24),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTile(BuildContext context, SectionModel section) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        title: Text(
          'Section ${section.order}: ${section.title}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          '${section.lessons.length} Lessons',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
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
          ...section.lessons.map((lesson) {
            return _buildLessonTile(context, lesson);
          }),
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
            title: const Text(
              'Quizzes',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text(
              'Test your knowledge',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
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
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTile(BuildContext context, LessonModel lesson) {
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
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: duration != null
          ? Text(duration, style: const TextStyle(fontSize: 12))
          : null,
      onTap: () {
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
      },
    );
  }
}
