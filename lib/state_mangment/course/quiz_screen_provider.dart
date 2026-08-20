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

  final List<Map<String, dynamic>> _userAnswers = [];

  String? _aiFeedback;
  bool _aiFeedbackLoading = false; // ✅ حالة تحميل التغذية الراجعة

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
  String? get aiFeedback => _aiFeedback;
  bool get aiFeedbackLoading => _aiFeedbackLoading; // ✅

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

  void _recordCurrentAnswer() {
    if (_selectedAnswerIndex == null) return;
    final currentQuestion = _questions[_currentIndex];
    final selectedAnswer = currentQuestion.answers[_selectedAnswerIndex!];

    _userAnswers.removeWhere((a) => a['question_id'] == currentQuestion.id);

    _userAnswers.add({
      'question_id': currentQuestion.id,
      'answer_id': selectedAnswer.id,
    });
  }

  void nextQuestion() {
    if (_selectedAnswerIndex == null || _isSubmitted) return;

    _recordCurrentAnswer();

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

    // سجل الإجابة الحالية إن وُجدت
    if (_selectedAnswerIndex != null) {
      _recordCurrentAnswer();
    }

    _percentage = (_questions.isNotEmpty)
        ? (_score / _questions.length) * 100
        : 0.0;

    notifyListeners();

    try {
      final api = ApiServices();
      final result = await api.post('student/attempts', {
        'quiz_id': quizId,
        'score': _percentage.toStringAsFixed(2),
      });

      int? attemptId;
      if (result is Map && result['data'] is Map) {
        attemptId = result['data']['id'];
      } else if (result is Map && result['id'] != null) {
        attemptId = result['id'];
      } else if (result is Map && result['attempt_id'] != null) {
        attemptId = result['attempt_id'];
      }

      if (attemptId != null) {
        await _fetchAiFeedback(attemptId);
      } else {
        debugPrint('⚠️ لم نستطع استخراج attemptId من الرد');
      }
    } catch (e) {
      debugPrint('❌ Failed to submit quiz result: $e');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> _fetchAiFeedback(int attemptId) async {
    _aiFeedbackLoading = true;
    notifyListeners(); // ✅ أظهر مؤشر التحميل

    try {
      final api = ApiServices();
      final futureFetch = api.post(
        'student/attempts/$attemptId/ai-feedback?language=عربي',
        {'answers': _userAnswers},
      );

      // ✅ انتظر على الأقل 2 ثانية
      final results = await Future.wait([
        futureFetch,
        Future.delayed(const Duration(seconds: 2)),
      ]);

      final response = results[0];

      if (response is Map && response['data'] is Map) {
        _aiFeedback = response['data']['ai_feedback'];
      } else {
        _aiFeedback = response?['ai_feedback'];
      }

      debugPrint('💡 AI Feedback: $_aiFeedback');
    } catch (e) {
      debugPrint('❌ Failed to fetch AI feedback: $e');
      _aiFeedback = null;
    } finally {
      _aiFeedbackLoading = false;
      notifyListeners(); // ✅ أخف المؤشر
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
    super.dispose();
  }
}
