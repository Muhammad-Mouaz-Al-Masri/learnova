// lib/state_mangment/notifications/notifications_provider.dart

import 'dart:convert'; // ✅ للتعامل مع jsonDecode
import 'package:flutter/material.dart';
import 'package:learnova/Models/Home_page/notifications/notifications_repo.dart';
import 'package:learnova/Models/notification/notification_model.dart';
import 'package:learnova/core/services/realtime_service.dart';

class NotificationsProvider extends ChangeNotifier {
  final NotificationsRepo _repo = NotificationsRepo();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  NotificationsProvider() {
    _initRealtime();
  }

  void _initRealtime() {
    RealtimeService.instance.onNotification = (data) {
      _handleRealTimeNotification(data);
    };
  }

  Future<void> fetchNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _repo.getNotifications();
      _unreadCount = _notifications.where((n) => n.readAt == null).length;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ دالة جديدة لتحديد الكل كمقروء
  Future<void> markAllAsRead() async {
    try {
      await _repo.markAllAsRead();
      // تحديث محلي: اجعل جميع الإشعارات مقروءة
      _notifications = _notifications.map((n) {
        return NotificationModel(
          id: n.id,
          title: n.title,
          body: n.body,
          type: n.type,
          readAt: DateTime.now().toIso8601String(),
          createdAt: n.createdAt,
          data: n.data,
        );
      }).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ markAllAsRead error: $e');
    }
  }

  void _handleRealTimeNotification(dynamic data) {
    try {
      Map<String, dynamic> json = {};

      if (data is String) {
        json = jsonDecode(data);
      } else if (data is Map) {
        json = Map<String, dynamic>.from(data);
      }

      final notification = NotificationModel.fromJson(json);
      _notifications.insert(0, notification);
      _unreadCount++;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ _handleRealTimeNotification error: $e');
    }
  }
}
