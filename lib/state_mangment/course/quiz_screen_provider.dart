import 'dart:async';
import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/question_model.dart';
import 'package:learnova/features/HomePage/courses/question_repo.dart';

class QuizScreenProvider extends ChangeNotifier {
  final int quizId;
  List<QuestionModel> _questions = [];
  int _currentIndex = 0;
  int?
  _selectedAnswerIndex; // index of selected answer within current question's answers
  bool _isLoading = true;
  String? _error;
  int _score = 0; // track correct answers
  Timer? _timer;
  Duration _remainingTime = Duration(minutes: 15); // default timer
  bool _isSubmitted = false;
  final int courseId;

  QuizScreenProvider({required this.quizId, required this.courseId}) {
    _loadQuestions();
    _startTimer();
  }

  List<QuestionModel> get questions => _questions;
  int get currentQuestionIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  double get progress =>
      totalQuestions > 0 ? (_currentIndex + 1) / totalQuestions : 0;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get score => _score;
  Duration get remainingTime => _remainingTime;
  bool get isSubmitted => _isSubmitted;
  bool get isLastQuestion => _currentIndex == _questions.length - 1;

  Future<void> _loadQuestions() async {
    try {
      _questions = await QuestionRepo().getQuestionsByQuizId(quizId, courseId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectAnswer(int answerIndex) {
    if (_isSubmitted) return;
    _selectedAnswerIndex = answerIndex;
    notifyListeners();
  }

  Future<void> nextQuestion() async {
    if (_selectedAnswerIndex == null || _isSubmitted) return;

    // check if correct (optional, for local scoring)
    final currentQuestion = _questions[_currentIndex];
    final selectedAnswer = currentQuestion.answers[_selectedAnswerIndex!];
    if (selectedAnswer.isCorrect == 1) {
      _score++;
    }

    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      _selectedAnswerIndex = null;
      notifyListeners();
    } else {
      // end of quiz
      await _submitQuiz();
    }
  }

  Future<void> _submitQuiz() async {
    _isSubmitted = true;
    _timer?.cancel();
    // TODO: send answers to backend API when ready
    notifyListeners();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        _remainingTime -= Duration(seconds: 1);
        notifyListeners();
      } else {
        _timer?.cancel();
        _submitQuiz(); // time's up
      }
    });
  }

  String get formattedTime {
    final mins = _remainingTime.inMinutes.toString().padLeft(2, '0');
    final secs = (_remainingTime.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
