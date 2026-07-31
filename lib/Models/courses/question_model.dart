import 'answer_model.dart';

class QuestionModel {
  final int id;
  final int quizId;
  final String questionText;
  final double points;
  final List<AnswerModel> answers;
  final String createdAt;
  final String updatedAt;

  QuestionModel({
    required this.id,
    required this.quizId,
    required this.questionText,
    required this.points,
    required this.answers,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'],
      quizId: json['quizz_id'],
      questionText: json['question_text'],
      points: double.tryParse(json['question_points'].toString()) ?? 0,
      answers: (json['answers'] as List<dynamic>)
          .map((e) => AnswerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}