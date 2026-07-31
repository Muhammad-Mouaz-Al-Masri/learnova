// lib/Models/courses/lesson_content.dart

class LessonContent {
  final int id;
  final String type;
  final String title;
  final int order;
  final String status;
  final int? duration;
  final String? playbackUrl; // موجود للفيديوهات، null لغيرها

  LessonContent({
    required this.id,
    required this.type,
    required this.title,
    required this.order,
    required this.status,
    this.duration,
    this.playbackUrl,
  });

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    return LessonContent(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      order: json['order'] ?? 0,
      status: json['status'] ?? '',
      duration: json['duration'] != null
          ? int.tryParse(json['duration'].toString())
          : null,
      playbackUrl: json['playback_url'], // موجود فقط للفيديو
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'order': order,
      'status': status,
      'duration': duration,
      'playback_url': playbackUrl,
    };
  }
}
