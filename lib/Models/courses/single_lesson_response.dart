// lib/Models/lessons/lesson_response.dart

import 'lesson_model.dart';

class LessonResponse {
  final int status;
  final String message;
  final LessonModel lesson;

  LessonResponse({
    required this.status,
    required this.message,
    required this.lesson,
  });

  factory LessonResponse.fromJson(Map<String, dynamic> json) {
    return LessonResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      lesson: LessonModel.fromJson(json['data'] ?? {}),
    );
  }
}