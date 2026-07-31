// lib/Models/courses/lesson_model.dart

import 'lesson_content.dart';

class LessonModel {
  final int id;
  final int sectionId;
  final String title;
  final List<LessonContent> lessonContents;
  final int order;
  final String createdAt;

  LessonModel({
    required this.id,
    required this.sectionId,
    required this.title,
    required this.lessonContents,
    required this.order,
    required this.createdAt,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    // ✅ تغير اسم الحقل من lesson_contents إلى contents
    final contents =
        (json['contents'] as List<dynamic>?)
            ?.map((e) => LessonContent.fromJson(e))
            .toList() ??
        [];
    return LessonModel(
      id: json['id'] ?? 0,
      sectionId: json['section_id'] ?? 0,
      title: json['title'] ?? '',
      lessonContents: contents,
      order: json['order'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section_id': sectionId,
      'title': title,
      'contents': lessonContents.map((c) => c.toJson()).toList(),
      'order': order,
      'created_at': createdAt,
    };
  }
}
