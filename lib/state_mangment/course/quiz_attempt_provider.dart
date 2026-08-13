import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/quiz_attempt_model.dart';
import 'package:learnova/features/HomePage/courses/quiz_attempt_repo.dart';

class QuizAttemptProvider extends ChangeNotifier {
  final int? quizId; // null = كل المحاولات، غير null = محاولات هذا الكويز
  List<QuizAttemptModel> attempts = [];
  bool isLoading = false;
  String? error;

  QuizAttemptProvider({this.quizId}) {
    fetchAttempts();
  }

  Future<void> fetchAttempts() async {
    isLoading = true;
    notifyListeners();
    try {
      final repo = QuizAttemptRepo();
      if (quizId != null) {
        attempts = await repo.getAttemptsByQuiz(quizId!);
      } else {
        attempts = await repo.getAllAttempts();
      }
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
