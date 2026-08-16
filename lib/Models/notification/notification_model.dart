// lib/Models/notifications/notification_model.dart

class NotificationModel {
  final String id;
  final String? title;
  final String? body;
  final String? type;
  final String? readAt;
  final String createdAt;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    this.title,
    this.body,
    this.type,
    this.readAt,
    required this.createdAt,
    this.data,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: data['title'] ?? json['title'] ?? 'Notification',
      body: data['body'] ?? json['body'] ?? '',
      type: data['type'] ?? json['type'] ?? '',
      readAt: json['read_at'],
      createdAt: json['created_at'] ?? '',
      data: data,
    );
  }
}
