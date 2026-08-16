// lib/features/HomePage/notifications/notifications_repo.dart

import 'package:flutter/material.dart';
import 'package:learnova/Models/notification/notification_model.dart';
import 'package:learnova/core/network/api_services.dart';

class NotificationsRepo {
  final ApiServices _api = ApiServices();

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final result = await _api.get('notifications');
      final data = result['data'] as Map<String, dynamic>? ?? {};
      final list = data['notifications'] as List<dynamic>? ?? [];
      return list
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('❌ getNotifications error: $e');
      rethrow;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _api.post('notifications/$notificationId/read', null);
    } catch (e) {
      debugPrint('❌ markAsRead error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _api.post('notifications/mark-as-read', null);
    } catch (e) {
      debugPrint('❌ markAllAsRead error: $e');
    }
  }
}
