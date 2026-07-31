class AnswerModel {
  final int id;
  final int questionId;
  final String answerText;
  final int isCorrect;
  final String createdAt;
  final String updatedAt;

  AnswerModel({
    required this.id,
    required this.questionId,
    required this.answerText,
    required this.isCorrect,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      id: json['id'],
      questionId: json['question_id'],
      answerText: json['answer_text'],
      isCorrect: json['is_correct'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}   