class QuizAttemptModel {
  final int id;
  final int studentId;
  final int quizId;
  final double score;
  final bool isPassed;
  final String createdAt;
  final String updatedAt;

  QuizAttemptModel({
    required this.id,
    required this.studentId,
    required this.quizId,
    required this.score,
    required this.isPassed,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) {
    return QuizAttemptModel(
      id: json['id'],
      studentId: json['student_id'],
      quizId: json['quiz_id'],
      score: (json['score'] is int)
          ? (json['score'] as int).toDouble()
          : double.tryParse(json['score'].toString()) ?? 0,
      isPassed: json['is_passed'] == 1 || json['is_passed'] == true,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}
