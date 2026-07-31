// lib/Models/courses/quiz_model.dart

class QuizModel {
  final int id;
  final int sectionId;
  final String title;
  final int passingScore;
  final int orderNumber;
  final String createdAt;
  final String updatedAt;

  QuizModel({
    required this.id,
    required this.sectionId,
    required this.title,
    required this.passingScore,
    required this.orderNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'] ?? 0,
      sectionId: json['section_id'] ?? 0,
      title: json['title'] ?? '',
      passingScore: json['passing_score'] ?? 0,
      orderNumber: json['order_number'] ?? 1,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section_id': sectionId,
      'title': title,
      'passing_score': passingScore,
      'order_number': orderNumber,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
