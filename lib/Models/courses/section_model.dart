// lib/Models/courses/section_model.dart

import 'lesson_model.dart';

class SectionModel {
  final int id;
  final int courseId;
  final String title;
  final int order;
  final List<LessonModel> lessons;

  SectionModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.order,
    required this.lessons,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: json['id'] ?? 0,
      courseId: json['course_id'] ?? 0,
      title: json['title'] ?? '',
      order: json['order'] ?? 0,
      lessons:
          (json['lessons'] as List<dynamic>?)
              ?.map((e) => LessonModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'order': order,
      'lessons': lessons.map((l) => l.toJson()).toList(),
    };
  }
}
