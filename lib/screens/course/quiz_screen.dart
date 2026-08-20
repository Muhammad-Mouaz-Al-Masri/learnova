import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/course/quiz_screen_provider.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class QuizScreen extends StatelessWidget {
  final int quizId;
  final String quizTitle;
  final int courseId;
  final double passingScore;

  const QuizScreen({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.courseId,
    required this.passingScore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;

    return ChangeNotifierProvider(
      create: (_) => QuizScreenProvider(
        quizId: quizId,
        courseId: courseId,
        passingScore: passingScore,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(color: primaryColor),
          title: Text(
            'Learnova',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.notifications_none_outlined,
                color: primaryColor,
              ),
              onPressed: () {},
            ),
          ],
        ),
        body: Consumer<QuizScreenProvider>(
          builder: (context, quizProvider, child) {
            if (quizProvider.isLoading) {
              return Center(
                child: CircularProgressIndicator(color: primaryColor),
              );
            }
            if (quizProvider.error != null) {
              return Center(
                child: Text(
                  'Error: ${quizProvider.error}',
                  style: TextStyle(color: textColor),
                ),
              );
            }
            if (quizProvider.isSubmitted) {
              return _buildResultView(quizProvider, primaryColor, textColor);
            }

            final currentQuestion =
                quizProvider.questions[quizProvider.currentQuestionIndex];
            final answers = currentQuestion.answers;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        // Progress & Timer
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Quiz Progress',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryTextColor,
                                  ),
                                ),
                                Text(
                                  'Question ${quizProvider.currentQuestionIndex + 1} of ${quizProvider.totalQuestions}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 18,
                                    color: primaryColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    quizProvider.formattedTime,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: quizProvider.progress,
                            minHeight: 6,
                            backgroundColor: dividerColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Question text
                        Text(
                          currentQuestion.questionText,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Options
                        ...List.generate(answers.length, (index) {
                          final isSelected =
                              quizProvider.selectedAnswerIndex == index;
                          final letter = String.fromCharCode(65 + index);
                          return _buildOptionCard(
                            context: context,
                            letter: letter,
                            text: answers[index].answerText,
                            isSelected: isSelected,
                            onTap: () => quizProvider.selectAnswer(index),
                            primaryColor: primaryColor,
                            cardColor: cardColor,
                            textColor: textColor,
                            secondaryTextColor: secondaryTextColor,
                            dividerColor: dividerColor,
                          );
                        }),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                // Bottom Button
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: quizProvider.selectedAnswerIndex != null
                              ? () => quizProvider.nextQuestion()
                              : null,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quizProvider.isLastQuestion
                                    ? 'Finish Quiz'
                                    : 'Next Question',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Focus Mode Active • Powered by Learnova Intelligence',
                        style: TextStyle(
                          fontSize: 11,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String letter,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    required Color primaryColor,
    required Color cardColor,
    required Color textColor,
    required Color secondaryTextColor,
    required Color dividerColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? primaryColor : dividerColor,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isSelected ? Colors.white : textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : textColor,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Colors.white, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultView(
    QuizScreenProvider quizProvider,
    Color primaryColor,
    Color textColor,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.quiz_outlined, size: 64, color: primaryColor),
            const SizedBox(height: 16),
            Text(
              'Quiz Completed!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your Score: ${quizProvider.score}/${quizProvider.totalQuestions}',
              style: TextStyle(fontSize: 18, color: textColor),
            ),

            // ✅ مؤشر تحميل AI Feedback
            if (quizProvider.aiFeedbackLoading) ...[
              const SizedBox(height: 24),
              Column(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: Lottie.asset(
                      'assets/animations/Ai-powered marketing tools abstract.json',
                      repeat: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'جاري تحليل أخطائك...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ],

            // ✅ عرض النتيجة النهائية إذا لم يكن التحميل مفعلاً
            if (!quizProvider.aiFeedbackLoading &&
                quizProvider.aiFeedback != null &&
                quizProvider.aiFeedback!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: primaryColor, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'AI Feedback',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      quizProvider.aiFeedback!,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
