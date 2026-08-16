// lib/Models/courses/lesson_content.dart

import 'package:flutter/material.dart';

class LessonContent {
  final int id;
  final String type;
  final String title;
  final int order;
  final String status;
  final int? duration;
  final String? playbackUrl;
  final String? downloadUrl;
  final String? textValue;
  final String? fileUrl;
  final String? contentUrl;

  LessonContent({
    required this.id,
    required this.type,
    required this.title,
    required this.order,
    required this.status,
    this.duration,
    this.playbackUrl,
    this.downloadUrl,
    this.textValue,
    this.fileUrl,
    this.contentUrl,
  });

  String? get url {
    return playbackUrl ?? downloadUrl ?? fileUrl ?? contentUrl;
  }

  bool get hasText => textValue != null && textValue!.isNotEmpty;

  bool get hasUrl => url != null && url!.isNotEmpty;

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    debugPrint('🔍 LessonContent JSON: $json');

    return LessonContent(
      id: json['id'] ?? 0,
      type: json['type']?.toString().toLowerCase() ?? '',
      title: json['title'] ?? '',
      order: json['order'] ?? 0,
      status: json['status'] ?? '',
      duration: json['duration'] != null
          ? int.tryParse(json['duration'].toString())
          : null,
      playbackUrl: json['playback_url'] ?? json['video_url'],
      downloadUrl: json['download_url'],
      textValue: json['text_value'],
      fileUrl: json['file_url'] ?? json['file_path'],
      contentUrl: json['content_url'],
    );
  }

  // ✅ إضافة toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'order': order,
      'status': status,
      'duration': duration,
      'playback_url': playbackUrl,
      'download_url': downloadUrl,
      'text_value': textValue,
      'file_url': fileUrl,
      'content_url': contentUrl,
    };
  }
}
