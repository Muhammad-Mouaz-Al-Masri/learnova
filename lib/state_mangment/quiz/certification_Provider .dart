import 'dart:async';
import 'package:flutter/material.dart';

class CertificationProvider extends ChangeNotifier {
  int currentQuestionIndex = 0;

  int remainingSeconds = 1800;
  int passRate = 80;
  Timer? _timer;

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void startTimer() {
    _timer?.cancel(); // احتياط إذا كان شغال

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  void resetTimer() {
    _timer?.cancel();
    remainingSeconds = 1800; // 30 دقيقة
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool loading = false;

  final List<Map<String, dynamic>> questions = [
    {
      "question":
          "Which cognitive process is most impacted by synaptic tagging during high-arousal states?",

      "answers": [
        "Semantic Categorization",
        "Long-term Potentiation (LTP)",
        "Sensory Transduction",
        "Visuospatial Sketchpad",
      ],

      "correctAnswer": 1,
    },

    {
      "question": "W2",

      "answers": [
        "Semantic Categorization",
        "Long-term Potentiation (LTP)",
        "Sensory Transduction",
        "Visuospatial Sketchpad",
      ],

      "correctAnswer": 1,
    },
  ];

  int? selectedAnswer;

  void selectAnswer(int index) {
    selectedAnswer = index;

    notifyListeners();
  }

  void nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      currentQuestionIndex++;

      selectedAnswer = null;

      notifyListeners();
    }
  }

  void resetQuestions() {
    currentQuestionIndex = 0;

    selectedAnswer = null;

    notifyListeners();
  }

  int get totalQuestions => questions.length;
  int get questionNumber => currentQuestionIndex + 1;

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> get currentQuestion => questions[currentQuestionIndex];

  double get progress => (currentQuestionIndex + 1) / questions.length;
}
