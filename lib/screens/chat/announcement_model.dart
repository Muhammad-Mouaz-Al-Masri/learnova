// lib/models/chat/announcement_model.dart

class AnnouncementModel {
  final int id;
  final int conversationId;
  final int userId;
  final String body;
  final bool isEdited;
  final bool isPinned;
  final bool isAiResponse;
  final String createdAt;
  final String senderName;
  final String? senderAvatarUrl;
  final int likesCount;
  final bool isLiked;
  final String? teacherReply;

  AnnouncementModel({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.body,
    required this.isEdited,
    required this.isPinned,
    required this.isAiResponse,
    required this.createdAt,
    required this.senderName,
    this.senderAvatarUrl,
    this.likesCount = 0,
    this.isLiked = false,
    this.teacherReply,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as Map<String, dynamic>? ?? {};
    final likes = json['likes'] as Map<String, dynamic>? ?? {};

    return AnnouncementModel(
      id: json['id'] ?? 0,
      conversationId: json['conversation_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      body: json['body'] ?? '',
      isEdited: json['is_edited'] == 1 || json['is_edited'] == true,
      isPinned: json['is_pinned'] == 1 || json['is_pinned'] == true,
      isAiResponse:
          json['is_ai_response'] == 1 || json['is_ai_response'] == true,
      createdAt: json['created_at'] ?? '',
      senderName: sender['name'] ?? '',
      senderAvatarUrl: sender['avatar_url'],
      likesCount: likes['count'] ?? 0,
      isLiked: likes['is_liked'] ?? false,
      teacherReply: json['teacher_reply'],
    );
  }
}
