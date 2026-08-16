// lib/features/chat/chat_repo.dart

import 'package:flutter/material.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/screens/chat/ChatMessageModel.dart';
import 'package:learnova/screens/chat/conversation_model.dart';

class ChatRepo {
  final ApiServices _api = ApiServices();

  // 1️⃣ جلب قائمة المحادثات
  Future<List<ConversationModel>> getConversations() async {
    try {
      final result = await _api.get('conversations');
      final data = result['data'] as List<dynamic>? ?? [];
      return data
          .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('❌ getConversations error: $e');
      rethrow;
    }
  }

  // 2️⃣ جلب رسائل محادثة معينة
  Future<List<ChatMessageModel>> getMessages(int conversationId) async {
    try {
      final result = await _api.get('conversations/$conversationId/messages');
      final data = result['data'] as List<dynamic>? ?? [];
      return data
          .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('❌ getMessages error: $e');
      rethrow;
    }
  }

  // 3️⃣ جلب الرسائل المثبتة
  Future<List<ChatMessageModel>> getPinnedMessages(int conversationId) async {
    try {
      final result = await _api.get('conversations/$conversationId/pinned');
      final data = result['data'] as List<dynamic>? ?? [];
      return data
          .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('❌ getPinnedMessages error: $e');
      rethrow;
    }
  }

  // 4️⃣ إرسال رسالة داخل محادثة
  Future<ChatMessageModel> sendMessage({
    required int conversationId,
    required String body,
  }) async {
    try {
      final result = await _api.post('conversations/$conversationId/messages', {
        'body': body,
      });
      return ChatMessageModel.fromJson(result['data']);
    } catch (e) {
      debugPrint('❌ sendMessage error: $e');
      rethrow;
    }
  }

  // ✅ تبديل الإعجاب على رسالة
  Future<void> toggleLike(int messageId) async {
    try {
      await _api.post('messages/$messageId/like', null);
    } catch (e) {
      debugPrint('❌ toggleLike error: $e');
      rethrow;
    }
  }

  // ✅ 5️⃣ إنشاء محادثة دعم فني (Support)
  Future<ConversationModel> createSupportConversation() async {
    try {
      final result = await _api.post('conversations/support', null);
      // النتيجة تحتوي على data
      return ConversationModel.fromJson(result['data']);
    } catch (e) {
      debugPrint('❌ createSupportConversation error: $e');
      rethrow;
    }
  }

  // ✅ 6️⃣ إنشاء شكوى (Complaint)
  Future<ConversationModel> createComplaintConversation({
    required String content,
    String? subjectType,
    int? subjectId,
  }) async {
    try {
      final body = <String, dynamic>{
        'content': content, // ✅ الحقل المطلوب
      };
      if (subjectType != null && subjectId != null) {
        body['subject_type'] = subjectType;
        body['subject_id'] = subjectId;
      }
      final result = await _api.post('conversations/complaints', body);
      return ConversationModel.fromJson(result['data']);
    } catch (e) {
      debugPrint('❌ createComplaintConversation error: $e');
      rethrow;
    }
  }

  // في ChatRepo
  Future<void> editMessage({
    required int messageId,
    required String newBody,
  }) async {
    try {
      await _api.put('messages/$messageId', {'body': newBody});
    } catch (e) {
      debugPrint('❌ editMessage error: $e');
      rethrow;
    }
  }

  Future<ConversationModel> createAiConversation() async {
    final result = await _api.post('conversations/ai-chat', null);
    return ConversationModel.fromJson(result['data']);
  }
}
