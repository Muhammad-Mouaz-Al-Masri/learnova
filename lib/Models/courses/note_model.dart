class NoteModel {
  final int? noteId; // ✅ معرف الملاحظة الفعلي
  final int studentId; // ✅ معرف الطالب
  final String studentName;
  final String? studentAvatar;
  final int lessonId;
  final String lessonTitle;
  final String noteText;
  final int videoTimestampSeconds;
  final bool isPrivate;
  final String createdAt;
  final String updatedAt;

  NoteModel({
    this.noteId,
    required this.studentId,
    this.studentName = '',
    this.studentAvatar,
    required this.lessonId,
    required this.lessonTitle,
    required this.noteText,
    required this.videoTimestampSeconds,
    required this.isPrivate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    final student = json['student'] as Map<String, dynamic>? ?? {};

    return NoteModel(
      noteId: json['note_id'] is int
          ? json['note_id']
          : int.tryParse(json['note_id']?.toString() ?? ''),
      studentId: student['id'] is int
          ? student['id']
          : int.tryParse(student['id'].toString() ?? '') ?? 0,
      studentName: student['full_name'] ?? '',
      studentAvatar: student['avatar_url'],
      lessonId: json['lesson_id'] is int
          ? json['lesson_id']
          : int.tryParse(json['lesson_id'].toString()) ?? 0,
      lessonTitle: json['lesson_title'] ?? '',
      noteText: json['note_text'] ?? '',
      videoTimestampSeconds: json['video_timestamp_seconds'] is int
          ? json['video_timestamp_seconds']
          : int.tryParse(json['video_timestamp_seconds'].toString()) ?? 0,
      isPrivate: json['is_private'] == 1 || json['is_private'] == '1',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}
