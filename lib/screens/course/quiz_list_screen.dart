import 'package:flutter/material.dart';
import 'package:learnova/features/HomePage/courses/quiz_model.dart';
import 'package:learnova/features/HomePage/courses/quiz_repo.dart';
import 'package:learnova/screens/course/quiz_screen.dart';
import 'package:learnova/screens/course/quiz_attempt_screen.dart';

class QuizListScreen extends StatefulWidget {
  final int sectionId;
  final String sectionTitle;
  final int courseId;

  const QuizListScreen({
    super.key,
    required this.sectionId,
    required this.sectionTitle,
    required this.courseId,
  });

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  late Future<List<QuizModel>> _quizzesFuture;

  @override
  void initState() {
    super.initState();
    _quizzesFuture = QuizRepo().getQuizzesBySectionId(widget.sectionId);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ استخراج ألوان الثيم الحالية
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;

    return Scaffold(
      backgroundColor: backgroundColor, // ✅ خلفية ديناميكية
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: primaryColor), // ✅
        title: Text(
          'Quizzes - ${widget.sectionTitle}',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: FutureBuilder<List<QuizModel>>(
        future: _quizzesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor), // ✅
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: TextStyle(color: textColor), // ✅
              ),
            );
          }
          final quizzes = snapshot.data ?? [];
          if (quizzes.isEmpty) {
            return Center(
              child: Text(
                'No quizzes available in this section.',
                style: TextStyle(fontSize: 16, color: secondaryTextColor), // ✅
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return Card(
                elevation: 2,
                color: cardColor, // ✅ لون البطاقة ديناميكي
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(
                        0.1,
                      ), // ✅ بدلاً من Purple.shade50
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.quiz_outlined,
                      color: primaryColor,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    quiz.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor, // ✅
                    ),
                  ),
                  subtitle: Text(
                    'Passing Score: ${quiz.passingScore}%',
                    style: TextStyle(
                      color: secondaryTextColor, // ✅
                      fontSize: 13,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.history,
                          color: secondaryTextColor, // ✅
                          size: 22,
                        ),
                        tooltip: 'View Attempts',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  QuizAttemptScreen(quizId: quiz.id),
                            ),
                          );
                        },
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: secondaryTextColor, // ✅
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          quizId: quiz.id,
                          quizTitle: quiz.title,
                          courseId: widget.courseId,
                          passingScore: quiz.passingScore.toDouble(),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
