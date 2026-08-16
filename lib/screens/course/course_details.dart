import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/lesson_content.dart';
import 'package:learnova/Models/courses/lesson_model.dart';
import 'package:learnova/Models/courses/section_model.dart';
import 'package:learnova/screens/chat/chat_screen.dart';
import 'package:learnova/screens/course/purchase_screen.dart';
import 'package:learnova/screens/course/review_and_rate_screen.dart';
import 'package:learnova/screens/course/text_content_viewer_screen.dart';
import 'package:learnova/screens/course/video_screen.dart';
import 'package:learnova/screens/course/quiz_list_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:learnova/state_mangment/course_chat_state.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseDetailsScreen extends StatelessWidget {
  final int courseId;

  const CourseDetailsScreen({super.key, required this.courseId});

  static const Color primaryPurple = Color(0xFF6C28E7);

  @override
  Widget build(BuildContext context) {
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
              body: Center(
                child: LottieBuilder.asset(
                  // استبدال الدائرة بالـ Lottie
                  'assets/animations/Online Learning Blue.json',
                ),
              ),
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
                  icon: Icon(Icons.chat_bubble_outline, color: primaryPurple),
                  onPressed: () {
                    final authProvider = context.read<AuthProvider>();
                    final currentUserId = authProvider.userModel?.id ?? 0;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => CourseChatState(),
                          child: CourseChat(
                            conversationId: 1, // 🔧 ضع معرف المحادثة الصحيح
                            title: 'Course Chat',
                            subjectId: course.id,
                            subjectType: 'Course', // ✅ نوع الشكوى
                            currentUserId: currentUserId, // ✅ تمرير المعرف
                          ),
                        ),
                      ),
                    );
                  },
                ),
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
                          child: course.coverImage.isNotEmpty
                              ? Image.network(
                                  course.coverImage,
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
                      color: textColor,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // المدرس + Enrolled
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.grey.shade200,
                        child: ClipOval(
                          child: course.teacher.avatarUrl.isNotEmpty
                              ? Image.network(
                                  course.teacher.avatarUrl,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.person,
                                    size: 18,
                                    color: textColor,
                                  ),
                                )
                              : Icon(Icons.person, size: 18, color: textColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        course.teacher.fullName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: secondaryTextColor,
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
                        course.title, // ✅ تمرير عنوان الكورس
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
                      color: cardColor,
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

  Widget _buildSectionTile(
    BuildContext context,
    SectionModel section,
    bool isEnrolled,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    String courseTitle, // ✅
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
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
              courseTitle, // ✅ تمرير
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
    String courseTitle,
  ) {
    return Container(
      padding: const EdgeInsets.only(left: 56, right: 16, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                // ✅ علامة الاكتمال
                if (lesson.isCompleted)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green,
                    ),
                  )
                else if (lesson.isLocked)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.lock,
                      size: 14,
                      color: secondaryTextColor,
                    ),
                  ),
                // ✅ عنوان الدرس
                Expanded(
                  child: Text(
                    lesson.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: lesson.isCompleted
                          ? FontWeight.w500
                          : FontWeight.w500,
                      color: lesson.isCompleted
                          ? textColor.withOpacity(0.7)
                          : textColor,
                      decoration: lesson.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                // ✅ نسبة المشاهدة
                if (lesson.watchedSeconds > 0 && !lesson.isCompleted)
                  Text(
                    '${lesson.watchedSeconds}s watched',
                    style: TextStyle(fontSize: 10, color: secondaryTextColor),
                  ),
              ],
            ),
          ),
          // ✅ عرض المحتويات
          ...lesson.lessonContents.map((content) {
            return _buildContentItem(
              context,
              content,
              lesson,
              isEnrolled,
              textColor,
              secondaryTextColor,
              courseTitle,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildContentItem(
    BuildContext context,
    LessonContent content,
    LessonModel lesson,
    bool isEnrolled,
    Color textColor,
    Color secondaryTextColor,
    String courseTitle,
  ) {
    IconData icon;
    Color iconColor;
    String typeLabel;

    switch (content.type) {
      case 'video':
        icon = lesson.isCompleted
            ? Icons.check_circle
            : Icons.play_circle_outline;
        iconColor = lesson.isCompleted ? Colors.green : primaryPurple;
        typeLabel = lesson.isCompleted ? 'Video • Completed' : 'Video';
        break;
      case 'pdf':
        icon = lesson.isCompleted
            ? Icons.check_circle
            : Icons.picture_as_pdf_outlined;
        iconColor = lesson.isCompleted ? Colors.green : Colors.red;
        typeLabel = lesson.isCompleted ? 'PDF • Completed' : 'PDF';
        break;
      case 'text_article':
      case 'text':
      case 'txt':
        icon = lesson.isCompleted ? Icons.check_circle : Icons.article_outlined;
        iconColor = lesson.isCompleted ? Colors.green : Colors.blue;
        typeLabel = lesson.isCompleted ? 'Article • Completed' : 'Article';
        break;
      default:
        icon = lesson.isCompleted
            ? Icons.check_circle
            : Icons.insert_drive_file;
        iconColor = lesson.isCompleted ? Colors.green : Colors.grey;
        typeLabel = lesson.isCompleted
            ? '${content.type} • Completed'
            : content.type;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: isEnrolled
            ? () => _handleContentTap(context, content, lesson, courseTitle)
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: lesson.isCompleted
                ? Colors.green.withOpacity(0.05)
                : isEnrolled
                ? iconColor.withOpacity(0.05)
                : Colors.grey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: lesson.isCompleted
                  ? Colors.green.withOpacity(0.3)
                  : isEnrolled
                  ? iconColor.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: lesson.isCompleted
                      ? Colors.green.withOpacity(0.1)
                      : iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      typeLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: lesson.isCompleted
                            ? textColor.withOpacity(0.7)
                            : textColor,
                      ),
                    ),
                    if (content.title.isNotEmpty &&
                        content.title != lesson.title)
                      Text(
                        content.title,
                        style: TextStyle(
                          fontSize: 11,
                          color: secondaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (!isEnrolled)
                Icon(Icons.lock, color: secondaryTextColor, size: 16)
              else if (lesson.isCompleted)
                Icon(Icons.check_circle, color: Colors.green, size: 18)
              else
                Icon(Icons.chevron_right, color: secondaryTextColor, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  void _handleContentTap(
    BuildContext context,
    LessonContent content,
    LessonModel lesson,
    String courseTitle, // ✅
  ) {
    if (content.type == 'video') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoScreen(
            contentId: content.id,
            playbackUrl: content.playbackUrl ?? content.url ?? '',
            lessonTitle: lesson.title,
            lessonId: lesson.id,
            courseId: courseId,
            courseTitle: courseTitle, // ✅
          ),
        ),
      );
    } else if (content.hasText) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TextContentViewerScreen(
            title: content.title.isNotEmpty ? content.title : lesson.title,
            content: content.textValue ?? '',
          ),
        ),
      );
    } else if (content.hasUrl) {
      _openContentUrl(context, content.url!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No content available for type: ${content.type}'),
        ),
      );
    }
  }

  void _openContentUrl(BuildContext context, String url) async {
    debugPrint('🔍 Opening content URL: $url');

    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        final launchedNormal = await launchUrl(uri);
        if (!launchedNormal) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Cannot open: $url')));
        }
      }
    } catch (e) {
      debugPrint('❌ Failed to open URL: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to open content: $e')));
    }
  }
}
