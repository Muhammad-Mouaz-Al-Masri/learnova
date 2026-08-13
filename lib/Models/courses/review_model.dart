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

  // ✅ دالة timeAgo المحسنة
  String get timeAgo {
    try {
      final date = DateTime.parse(createdAt).toLocal();
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inSeconds < 60) {
        return 'just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        final weeks = (difference.inDays / 7).floor();
        return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
      } else if (difference.inDays < 365) {
        final months = (difference.inDays / 30).floor();
        return '$months ${months == 1 ? 'month' : 'months'} ago';
      } else {
        final years = (difference.inDays / 365).floor();
        return '$years ${years == 1 ? 'year' : 'years'} ago';
      }
    } catch (e) {
      return ''; // في حالة فشل التحويل
    }
  }
}
