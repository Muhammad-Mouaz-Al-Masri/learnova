import 'dart:async';
import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/question_model.dart';
import 'package:learnova/features/HomePage/courses/question_repo.dart';
import 'package:learnova/core/network/api_services.dart';

class QuizScreenProvider extends ChangeNotifier {
  final int quizId;
  final int courseId;
  final double passingScore;

  List<QuestionModel> _questions = [];
  int _currentIndex = 0;
  int? _selectedAnswerIndex;
  bool _isLoading = true;
  String? _error;
  int _score = 0;
  double _percentage = 0.0;
  Timer? _timer;
  Duration _remainingTime = const Duration(minutes: 15);
  bool _isSubmitted = false;
  bool _isSubmitting = false;

  /* final AudioPlayer _audioPlayer =
      AudioPlayer(); // ✅ نفس الاسم لكن من just_audio*/

  // Getters
  List<QuestionModel> get questions => _questions;
  int get currentQuestionIndex => _currentIndex;
  int get totalQuestions => _questions.length;
  double get progress =>
      totalQuestions > 0 ? (_currentIndex + 1) / totalQuestions : 0;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get score => _score;
  double get percentage => _percentage;
  bool get isSubmitted => _isSubmitted;
  bool get isSubmitting => _isSubmitting;
  bool get isLastQuestion => _currentIndex == _questions.length - 1;
  Duration get remainingTime => _remainingTime;

  QuizScreenProvider({
    required this.quizId,
    required this.courseId,
    required this.passingScore,
  }) {
    _loadQuestions();
    _startTimer();
  }

  Future<void> _loadQuestions() async {
    try {
      _questions = await QuestionRepo().getQuestionsByQuizId(courseId, quizId);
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

  void nextQuestion() {
    if (_selectedAnswerIndex == null || _isSubmitted) return;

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
      _submitQuiz();
    }
  }

  Future<void> _submitQuiz() async {
    if (_isSubmitted) return;
    _isSubmitted = true;
    _isSubmitting = true;
    _timer?.cancel();

    _percentage = (_questions.isNotEmpty)
        ? (_score / _questions.length) * 100
        : 0.0;

    notifyListeners();

    // ✅ تشغيل الصوت باستخدام just_audio
    /* if (_percentage >= passingScore) {
      await _audioPlayer.setAsset('assets/audio/correct-.mp3');
      _audioPlayer.play();
    } else {
      await _audioPlayer.setAsset('assets/audio/wrong-answer.mp3');
      _audioPlayer.play();
    }*/

    try {
      final api = ApiServices();
      await api.post('student/attempts', {
        'quiz_id': quizId,
        'score': _percentage.toStringAsFixed(2),
      });
    } catch (e) {
      debugPrint('❌ Failed to submit quiz result: $e');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        _remainingTime -= const Duration(seconds: 1);
        notifyListeners();
      } else {
        _timer?.cancel();
        _submitQuiz();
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
    // _audioPlayer.dispose();
    super.dispose();
  }
}
