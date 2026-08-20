import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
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
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/screens/Auth/log_in_screen.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/widgets/loading_widget.dart'; // ✅ استيراد LoadingWidget

class CourseDetailsScreen extends StatefulWidget {
  final int courseId;
  const CourseDetailsScreen({super.key, required this.courseId});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  bool? _isGuest; // true إذا لا يوجد توكن (ضيف)
  static const Color primaryPurple = Color(0xFF6C28E7);

  @override
  void initState() {
    super.initState();
    _loadGuestStatus();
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

  Widget _buildColoredStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.18), color.withOpacity(0.06)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 23),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ نافذة منبثقة تطلب تسجيل الدخول (بدون زر تحميل)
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
              backgroundColor: primaryPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  void _EnrollCourseDialog(BuildContext context, id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Enroll Required'),
        content: const Text(
          'Please enroll the course to access this feature.',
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
                MaterialPageRoute(builder: (_) => PurchaseScreen(courseId: id)),
              ).then((result) {
                if (result == true && context.mounted) {
                  context.read<CourseDetailsProvider>().loadCourse();
                }
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('enroll'),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionCards(
    Course course,
    Color textColor,
    Color secondaryTextColor,
  ) {
    final interaction = course.interactionIndicators;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.25,

      // ⬅️ زدنا الارتفاع
      children: [
        _buildColoredStatCard(
          icon: Icons.star_rounded,
          value: course.rating.average.toStringAsFixed(1),
          label: 'Rating',
          color: Colors.amber,
          textColor: textColor,
        ),

        _buildColoredStatCard(
          icon: Icons.people_alt_rounded,
          value: '${course.enrolledStudentsCount}',
          label: 'Students',
          color: primaryPurple,
          textColor: textColor,
        ),

        _buildColoredStatCard(
          icon: Icons.chat_bubble_outline_rounded,
          value: _formatInteractionValue(interaction.chatActivity),
          label: 'Chat Activity',
          color: Colors.blue,
          textColor: textColor,
        ),

        _buildColoredStatCard(
          icon: Icons.speed_rounded,
          value: _formatInteractionValue(interaction.responseSpeed),
          label: 'Response Speed',
          color: Colors.orange,
          textColor: textColor,
        ),
      ],
    );
  }

  Widget _buildInteractionItem({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: iconColor.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 12, color: secondaryTextColor),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatInteractionValue(String value) {
    if (value.isEmpty || value == 'null') {
      return 'Not available';
    }

    switch (value.toLowerCase()) {
      case 'very_high':
        return 'Very High';

      case 'high':
        return 'High';

      case 'normal':
        return 'Normal';

      case 'medium':
        return 'Medium';

      case 'low':
        return 'Low';

      case 'very_low':
        return 'Very Low';

      case 'fast':
        return 'Fast';

      case 'slow':
        return 'Slow';

      default:
        return value
            .replaceAll('_', ' ')
            .split(' ')
            .map(
              (word) => word.isEmpty
                  ? ''
                  : '${word[0].toUpperCase()}${word.substring(1)}',
            )
            .join(' ');
    }
  }

  Widget _buildPriceSection(
    Course course,
    Color textColor,
    Color secondaryTextColor,
  ) {
    final pricing = course.pricing;

    if (pricing.hasActiveDiscount) {
      return Column(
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

          const SizedBox(height: 4),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '\$${pricing.finalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: primaryPurple,
                ),
              ),

              const SizedBox(width: 8),

              Text(
                '\$${pricing.originalPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 15,
                  color: secondaryTextColor,
                  decoration: TextDecoration.lineThrough,
                  decorationThickness: 2,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${pricing.discountPercentage.toStringAsFixed(0)}% OFF',
              style: const TextStyle(
                color: Colors.green,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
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
        const SizedBox(height: 4),
        Text(
          '\$${pricing.finalPrice.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: primaryPurple,
          ),
        ),
      ],
    );
  }

  Widget _buildCourseScheduleCard(
    Course course,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    final hasStartDate =
        course.startDate.isNotEmpty && course.startDate != 'null';

    final hasEndDate = course.endDate.isNotEmpty && course.endDate != 'null';

    // إذا لم يكن هناك تاريخ بداية أو نهاية
    if (!hasStartDate && !hasEndDate) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: primaryPurple,
                  size: 21,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                'Course Schedule',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              if (hasStartDate)
                Expanded(
                  child: _buildDateItem(
                    Icons.play_circle_outline,
                    'Starts',
                    _formatDate(course.startDate),
                    Colors.green,
                    textColor,
                    secondaryTextColor,
                  ),
                ),

              if (hasStartDate && hasEndDate) const SizedBox(width: 12),

              if (hasEndDate)
                Expanded(
                  child: _buildDateItem(
                    Icons.event_available_outlined,
                    'Ends',
                    _formatDate(course.endDate),
                    Colors.orange,
                    textColor,
                    secondaryTextColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateItem(
    IconData icon,
    String label,
    String value,
    Color iconColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    if (date.isEmpty || date == 'null') {
      return '-';
    }

    try {
      final parsedDate = DateTime.parse(date);

      return '${parsedDate.day.toString().padLeft(2, '0')}/'
          '${parsedDate.month.toString().padLeft(2, '0')}/'
          '${parsedDate.year}';
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isGuest == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: LoadingWidget(),
      );
    }

    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? backgroundColor;

    return ChangeNotifierProvider(
      create: (_) => CourseDetailsProvider(courseId: widget.courseId),
      child: Consumer<CourseDetailsProvider>(
        builder: (context, provider, child) {
          // ✅ استبدال Lottie بـ LoadingWidget
          if (provider.isLoading) {
            return const Scaffold(
              backgroundColor: Colors.white,
              body: LoadingWidget(),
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
                // زر الشات مع التحقق من الضيف
                IconButton(
                  icon: Icon(Icons.chat_bubble_outline, color: primaryPurple),
                  onPressed: () {
                    if (_isGuest!) {
                      _showGuestLoginDialog(context);
                      return;
                    } else if (!course.isEnrolled) {
                      showAboutDialog(context: context);
                    }

                    // للمستخدم المسجل
                    final authProvider = context.read<AuthProvider>();
                    final currentUserId = authProvider.userModel?.id ?? 0;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => CourseChatState(),
                          child: CourseChat(
                            conversationId: 1,
                            title: 'Course Chat',
                            subjectId: course.id,
                            subjectType: 'Course',
                            currentUserId: currentUserId,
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
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildCourseScheduleCard(
                    course,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),

                  const SizedBox(height: 20),

                  // السعر + زر Enroll (مع التحقق من الضيف)
                  // السعر + زر Enroll
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildPriceSection(
                          course,
                          textColor,
                          secondaryTextColor,
                        ),
                      ),

                      const SizedBox(width: 12),

                      ElevatedButton(
                        onPressed: course.isEnrolled
                            ? null
                            : () {
                                if (_isGuest!) {
                                  _showGuestLoginDialog(context);
                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PurchaseScreen(courseId: course.id),
                                  ),
                                ).then((result) {
                                  if (result == true && context.mounted) {
                                    context
                                        .read<CourseDetailsProvider>()
                                        .loadCourse();
                                  }
                                });
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: course.isEnrolled
                              ? Colors.grey
                              : primaryPurple,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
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

                  // Course Statistics & Experience
                  _buildInteractionCards(course, textColor, secondaryTextColor),

                  const SizedBox(height: 28),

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
                        course.title,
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

  // ---------- دوال مساعدة (بدون تغيير) ----------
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
    String courseTitle,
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
              courseTitle,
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
                          courseId: widget.courseId,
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
                Expanded(
                  child: Text(
                    lesson.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: lesson.isCompleted
                          ? textColor.withOpacity(0.7)
                          : textColor,
                      decoration: lesson.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                if (lesson.watchedSeconds > 0 && !lesson.isCompleted)
                  Text(
                    '${lesson.watchedSeconds}s watched',
                    style: TextStyle(fontSize: 10, color: secondaryTextColor),
                  ),
              ],
            ),
          ),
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
    String courseTitle,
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
            courseId: widget.courseId,
            courseTitle: courseTitle,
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
