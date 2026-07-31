class ReviewModel {
  final int id;
  final int courseId;
  final int studentId;
  final int rating;
  final String? reviewText;
  final String createdAt;
  final String updatedAt;
  final String userName;
  final String userImage;

  ReviewModel({
    required this.id,
    required this.courseId,
    required this.studentId,
    required this.rating,
    this.reviewText,
    required this.createdAt,
    required this.updatedAt,
    required this.userName,
    required this.userImage,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      courseId: json['course_id'],
      studentId: json['student_id'],
      rating: json['rating'],
      reviewText: json['review_text'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      userName: json['student']?['name'] ?? 'مستخدم',
      userImage: json['student']?['avatar_url'] ?? '',
    );
  }

  String get timeAgo {
    final date = DateTime.tryParse(createdAt);
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 30) return '${diff.inDays ~/ 30} شهر';
    if (diff.inDays > 0) return '${diff.inDays} يوم';
    if (diff.inHours > 0) return '${diff.inHours} ساعة';
    return '${diff.inMinutes} دقيقة';
  }
}
