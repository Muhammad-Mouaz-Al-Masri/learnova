// lib/state_mangment/AI/ai_state.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:learnova/core/services/realtime_service.dart';
import 'package:learnova/screens/chat/ChatMessageModel.dart';
import 'package:learnova/screens/chat/ChatRepo.dart';

class AIState extends ChangeNotifier {
  final ChatRepo _repo = ChatRepo();
  final int currentUserId;

  int? _conversationId;
  List<ChatMessageModel> _messages = [];
  bool _isLoading = true;
  String? _error;
  bool _isSending = false;
  bool _disposed = false;

  AIState({required this.currentUserId}) {
    _initialize();
  }

  List<ChatMessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;
  int? get conversationId => _conversationId;

  Future<void> _initialize() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // ✅ إنشاء أو استرجاع محادثة AI
      final conversation = await _repo.createAiConversation();
      _conversationId = conversation.id;

      // ✅ تحميل الرسائل السابقة
      await _loadMessages();

      // ✅ الاستماع للرسائل الجديدة عبر WebSocket
      _listenToAiMessages();

      // ✅ الاشتراك في القناة (تأكد من الاتصال)
      if (_conversationId != null) {
        await Future.delayed(const Duration(seconds: 1));
        RealtimeService.instance.subscribeToConversation(_conversationId!);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ دالة لإعادة التحميل (لزر إعادة المحاولة)
  Future<void> reload() async {
    await _initialize();
  }

  Future<void> _loadMessages() async {
    if (_conversationId == null || _disposed) return;
    try {
      final list = await _repo.getMessages(_conversationId!);
      // الأقدم أولاً
      _messages = list.reversed.toList();
      notifyListeners();
    } catch (e) {
      debugPrint('❌ loadMessages error: $e');
    }
  }

  void _listenToAiMessages() {
    if (_conversationId == null) return;

    RealtimeService.instance.onChatMessage = (channel, data) {
      if (_disposed) return;

      try {
        Map<String, dynamic> messageMap;
        if (data is String) {
          messageMap = json.decode(data);
        } else if (data is Map) {
          messageMap = Map<String, dynamic>.from(data);
        } else {
          return;
        }

        final message = ChatMessageModel.fromJson(messageMap);
        if (message.conversationId == _conversationId) {
          // تجنب التكرار
          if (!_messages.any((m) => m.id == message.id)) {
            _messages.add(message);
            notifyListeners();
          }
        }
      } catch (e) {
        debugPrint('❌ parse incoming AI message error: $e');
      }
    };
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || _conversationId == null || _isSending) return;

    _isSending = true;
    notifyListeners();

    try {
      // إرسال الرسالة عبر REST
      final sentMessage = await _repo.sendMessage(
        conversationId: _conversationId!,
        body: text.trim(),
      );

      // أضف الرسالة فورًا إذا لم تكن موجودة
      if (!_messages.any((m) => m.id == sentMessage.id)) {
        _messages.add(sentMessage);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ send AI message error: $e');
      // يمكن إضافة رسالة خطأ للمستخدم
      _error = 'فشل إرسال الرسالة: ${e.toString()}';
      notifyListeners();
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  void stopListening() {
    if (_conversationId != null) {
      RealtimeService.instance.unsubscribeFromConversation(_conversationId!);
      RealtimeService.instance.onChatMessage = null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    stopListening();
    super.dispose();
  }
}
