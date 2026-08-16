// lib/Models/chat/conversation_model.dart

class ConversationModel {
  final int id;
  final String type;
  final String? subtype;
  final String status;
  final String createdAt;
  final bool isActive;
  final String? activeAdmin;

  ConversationModel({
    required this.id,
    required this.type,
    this.subtype,
    required this.status,
    required this.createdAt,
    this.isActive = false,
    this.activeAdmin,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      subtype: json['subtype'],
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
      isActive: json['is_active'] ?? false,
      activeAdmin: json['active_admin'],
    );
  }
}