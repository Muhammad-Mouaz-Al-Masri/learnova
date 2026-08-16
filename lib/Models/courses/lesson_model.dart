// lib/Models/courses/lesson_model.dart

import 'lesson_content.dart';

class LessonModel {
  final int id;
  final int sectionId;
  final String title;
  final List<LessonContent> lessonContents;
  final int order;
  final String createdAt;
  final bool isPreview;
  final bool isLocked;
  final bool isCompleted;
  final int watchedSeconds;

  LessonModel({
    required this.id,
    required this.sectionId,
    required this.title,
    required this.lessonContents,
    required this.order,
    required this.createdAt,
    this.isPreview = false,
    this.isLocked = false,
    this.isCompleted = false,
    this.watchedSeconds = 0,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final contents =
        (json['contents'] as List<dynamic>?)
            ?.map((e) => LessonContent.fromJson(e))
            .toList() ??
        [];

    final progress = json['progress'] as Map<String, dynamic>? ?? {};

    return LessonModel(
      id: json['id'] ?? 0,
      sectionId: json['section_id'] ?? 0,
      title: json['title'] ?? '',
      lessonContents: contents,
      order: json['order'] ?? 0,
      createdAt: json['created_at'] ?? '',
      isPreview: json['is_preview'] ?? false,
      isLocked: json['is_locked'] ?? false,
      isCompleted: progress['is_completed'] ?? false,
      watchedSeconds: progress['watched_seconds'] ?? 0,
    );
  }

  // ✅ إضافة toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section_id': sectionId,
      'title': title,
      'contents': lessonContents.map((c) => c.toJson()).toList(),
      'order': order,
      'created_at': createdAt,
      'is_preview': isPreview,
      'is_locked': isLocked,
      'progress': {
        'watched_seconds': watchedSeconds,
        'is_completed': isCompleted,
      },
    };
  }
}
