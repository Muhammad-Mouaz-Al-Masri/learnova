import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/course/quiz_attempt_provider.dart';
import 'package:provider/provider.dart';

class QuizAttemptScreen extends StatelessWidget {
  final int? quizId; // إذا أردت تصفية محاولات كويز معين فقط

  const QuizAttemptScreen({Key? key, this.quizId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ استخراج ألوان الثيم
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;

    return ChangeNotifierProvider(
      create: (_) => QuizAttemptProvider(quizId: quizId),
      child: Scaffold(
        backgroundColor: backgroundColor, // ✅
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor), // ✅
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Quiz Attempts',
            style: TextStyle(
              color: textColor, // ✅
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        body: Consumer<QuizAttemptProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return Center(
                child: CircularProgressIndicator(color: primaryColor), // ✅
              );
            }
            if (provider.error != null) {
              return Center(
                child: Text(
                  'Error: ${provider.error}',
                  style: TextStyle(color: textColor), // ✅
                ),
              );
            }
            if (provider.attempts.isEmpty) {
              return Center(
                child: Text(
                  'No attempts yet.',
                  style: TextStyle(
                    color: secondaryTextColor, // ✅
                    fontSize: 16,
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.attempts.length,
              itemBuilder: (context, index) {
                final attempt = provider.attempts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: cardColor, // ✅ لون البطاقة ديناميكي
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: attempt.isPassed
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      child: Icon(
                        attempt.isPassed ? Icons.check : Icons.close,
                        color: attempt.isPassed ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      'Attempt #${attempt.id}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor, // ✅
                      ),
                    ),
                    subtitle: Text(
                      'Score: ${attempt.score}%  •  ${_formatDate(attempt.createdAt)}',
                      style: TextStyle(color: secondaryTextColor), // ✅
                    ),
                    trailing: Text(
                      attempt.isPassed ? 'Passed' : 'Failed',
                      style: TextStyle(
                        color: attempt.isPassed ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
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

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoDate;
    }
  }
}
