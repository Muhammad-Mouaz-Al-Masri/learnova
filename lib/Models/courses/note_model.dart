class NoteModel {
  final int? id; // ✅ معرف الملاحظة (قد لا يكون موجوداً)
  final int studentId; // ✅ معرف الطالب (من student.id)
  final String studentName; // ✅ اسم الطالب
  final String? studentAvatar; // ✅ صورة الطالب
  final int lessonId;
  final String lessonTitle;
  final String noteText;
  final int videoTimestampSeconds;
  final bool isPrivate;
  final String createdAt;
  final String updatedAt;

  NoteModel({
    this.id,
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
    // ✅ استخراج بيانات الطالب من الكائن المتداخل
    final student = json['student'] as Map<String, dynamic>? ?? {};

    return NoteModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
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

  // ✅ دالة لتحويل الكائن إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student': {
        'id': studentId,
        'full_name': studentName,
        'avatar_url': studentAvatar,
      },
      'lesson_id': lessonId,
      'lesson_title': lessonTitle,
      'note_text': noteText,
      'video_timestamp_seconds': videoTimestampSeconds,
      'is_private': isPrivate ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  String toString() {
    return 'NoteModel(id: $id, studentId: $studentId, studentName: $studentName, noteText: $noteText, timestamp: $videoTimestampSeconds, isPrivate: $isPrivate)';
  }
}
