// lib/state_mangment/course_chat_state.dart

import 'package:flutter/material.dart';
import 'package:learnova/core/services/realtime_service.dart';
import 'dart:convert';

import 'package:learnova/screens/chat/ChatMessageModel.dart';
import 'package:learnova/screens/chat/ChatRepo.dart';
import 'package:learnova/screens/chat/announcement_model.dart';
import 'package:learnova/screens/chat/conversation_model.dart';

class CourseChatState extends ChangeNotifier {
  final ChatRepo _repo = ChatRepo();
  bool _disposed = false;

  List<ConversationModel> _conversations = [];
  List<ChatMessageModel> _messages = [];
  List<ChatMessageModel> _pinnedMessages = [];
  List<AnnouncementModel> _announcements = [];

  bool _isLoadingConversations = false;
  bool _isLoadingMessages = false;
  bool _isLoadingAnnouncements = false;
  String? _error;

  int _currentUserId = 0;
  int? _currentCourseId; // ✅ تخزين معرف الدورة الحالية

  // Getters
  List<ConversationModel> get conversations => _conversations;
  List<ChatMessageModel> get messages => _messages;
  List<ChatMessageModel> get pinnedMessages => _pinnedMessages;
  List<AnnouncementModel> get announcements => _announcements;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isLoadingMessages => _isLoadingMessages;
  bool get isLoadingAnnouncements => _isLoadingAnnouncements;
  String? get error => _error;
  int get currentUserId => _currentUserId;
  int? get currentCourseId => _currentCourseId;

  void setCurrentUserId(int userId) {
    _currentUserId = userId;
    notifyListeners();
  }

  void setCurrentCourseId(int courseId) {
    _currentCourseId = courseId;
  }

  // ==================== تحميل المحادثات ====================
  Future<void> loadConversations() async {
    if (_disposed) return;
    _isLoadingConversations = true;
    _error = null;
    notifyListeners();

    try {
      _conversations = await _repo.getConversations();
      if (_disposed) return;
      _isLoadingConversations = false;
      notifyListeners();
    } catch (e) {
      if (_disposed) return;
      _error = e.toString();
      _isLoadingConversations = false;
      notifyListeners();
    }
  }

  // ==================== تحميل الرسائل والإعلانات معاً ====================
  Future<void> loadMessages(int conversationId, {int? courseId}) async {
    if (_disposed) return;
    _isLoadingMessages = true;
    _error = null;
    notifyListeners();

    try {
      // تحميل الرسائل
      _messages = (await _repo.getMessages(conversationId)).reversed.toList();
      _pinnedMessages = await _repo.getPinnedMessages(conversationId);

      // ✅ تحميل الإعلانات إذا كان لدينا courseId
      if (courseId != null) {
        _currentCourseId = courseId;
        await _loadAnnouncements(courseId);
      }

      if (_disposed) return;
      _isLoadingMessages = false;
      notifyListeners();
    } catch (e) {
      if (_disposed) return;
      _error = e.toString();
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  // ==================== تحميل الإعلانات (داخلية) ====================
  Future<void> _loadAnnouncements(int courseId) async {
    if (_disposed) return;
    _isLoadingAnnouncements = true;
    notifyListeners();

    try {
      _announcements = await _repo.getCourseAnnouncements(courseId);
      if (_disposed) return;
      _isLoadingAnnouncements = false;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ loadAnnouncements error: $e');
      _isLoadingAnnouncements = false;
      notifyListeners();
    }
  }

  // ==================== تحميل الإعلانات (عامة، يمكن استدعاؤها من الخارج) ====================
  Future<void> loadAnnouncements(int courseId) async {
    await _loadAnnouncements(courseId);
  }

  // ==================== إرسال رسالة ====================
  Future<void> sendMessage(int conversationId, String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _repo.sendMessage(conversationId: conversationId, body: text);
    } catch (e) {
      debugPrint('❌ sendMessage error: $e');
    }
  }

  // ==================== إنشاء محادثة دعم ====================
  Future<ConversationModel?> createSupportConversation() async {
    try {
      final conversation = await _repo.createSupportConversation();
      await loadConversations();
      return conversation;
    } catch (e) {
      debugPrint('❌ createSupportConversation error: $e');
      return null;
    }
  }

  // ==================== إنشاء شكوى مع موضوع ====================
  Future<int?> createComplaintAndSend({
    required String complaintText,
    required String subjectType,
    required int subjectId,
  }) async {
    try {
      final conversation = await _repo.createComplaintConversation(
        content: complaintText,
        subjectType: subjectType,
        subjectId: subjectId,
      );

      await loadConversations();
      return conversation.id;
    } catch (e) {
      debugPrint('❌ createComplaintAndSend error: $e');
      return null;
    }
  }

  // ==================== إنشاء شكوى عامة ====================
  Future<int?> createGeneralComplaint({required String complaintText}) async {
    try {
      final conversation = await _repo.createComplaintConversation(
        content: complaintText,
      );
      await loadConversations();
      return conversation.id;
    } catch (e) {
      debugPrint('❌ createGeneralComplaint error: $e');
      return null;
    }
  }

  // ==================== تبديل الإعجاب ====================
  Future<void> toggleLike(int messageId) async {
    try {
      await _repo.toggleLike(messageId);
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        final message = _messages[index];
        final updatedMessage = ChatMessageModel(
          id: message.id,
          conversationId: message.conversationId,
          userId: message.userId,
          body: message.body,
          isEdited: message.isEdited,
          isPinned: message.isPinned,
          isAiResponse: message.isAiResponse,
          createdAt: message.createdAt,
          senderName: message.senderName,
          senderAvatarUrl: message.senderAvatarUrl,
          likesCount: message.isLiked
              ? message.likesCount - 1
              : message.likesCount + 1,
          isLiked: !message.isLiked,
          teacherReply: message.teacherReply,
        );
        _messages[index] = updatedMessage;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ toggleLike state error: $e');
    }
  }

  // ==================== تعديل الرسالة ====================
  Future<void> editMessage({
    required int messageId,
    required String newBody,
  }) async {
    try {
      await _repo.editMessage(messageId: messageId, newBody: newBody);
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        final message = _messages[index];
        final updated = ChatMessageModel(
          id: message.id,
          conversationId: message.conversationId,
          userId: message.userId,
          body: newBody,
          isEdited: true,
          isPinned: message.isPinned,
          isAiResponse: message.isAiResponse,
          createdAt: message.createdAt,
          senderName: message.senderName,
          senderAvatarUrl: message.senderAvatarUrl,
          likesCount: message.likesCount,
          isLiked: message.isLiked,
          teacherReply: message.teacherReply,
        );
        _messages[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ editMessage state error: $e');
    }
  }

  // ==================== WebSocket - الاستماع للرسائل الجديدة ====================
  void listenToMessages(int conversationId) async {
    if (_disposed) return;

    final realtime = RealtimeService.instance;

    try {
      await realtime.connect();

      if (_disposed) return;

      realtime.onChatMessage = (channel, data) {
        if (_disposed) return;

        debugPrint('========================================');
        debugPrint('💬 COURSE CHAT REALTIME CALLBACK');
        debugPrint('💬 CHANNEL: $channel');
        debugPrint('💬 DATA: $data');
        debugPrint('========================================');

        final expectedChannel = 'private-conversation.$conversationId';

        if (channel != expectedChannel) {
          debugPrint('⚠️ Wrong channel');

          debugPrint('Expected: $expectedChannel');

          debugPrint('Received: $channel');

          return;
        }

        try {
          dynamic messageData = data;

          if (messageData is String) {
            messageData = jsonDecode(messageData);
          }

          if (messageData is! Map) {
            debugPrint('❌ Invalid realtime message data');

            return;
          }

          final json = Map<String, dynamic>.from(messageData);

          debugPrint('📦 Parsed message JSON: $json');

          final message = ChatMessageModel.fromJson(json);

          debugPrint('🆔 Message ID: ${message.id}');

          debugPrint('💬 Message body: ${message.body}');

          debugPrint('👤 User ID: ${message.userId}');

          debugPrint('🤖 AI: ${message.isAiResponse}');

          if (message.conversationId != conversationId) {
            debugPrint('⚠️ Message belongs to another conversation');

            return;
          }

          final alreadyExists = _messages.any((item) => item.id == message.id);

          if (alreadyExists) {
            debugPrint('⚠️ Message ${message.id} already exists');

            return;
          }

          _messages.add(message);

          debugPrint('✅ NEW REALTIME MESSAGE ADDED: ${message.id}');

          notifyListeners();
        } catch (e, stackTrace) {
          debugPrint('❌ Failed to parse incoming message: $e');

          debugPrint('$stackTrace');
        }
      };

      await realtime.subscribeToConversation(conversationId);

      debugPrint('✅ Listening to conversation $conversationId');
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to listen to conversation: $e');

      debugPrint('$stackTrace');
    }
  }

  // ==================== إيقاف الاستماع ====================
  Future<void> stopListening(int conversationId) async {
    if (_disposed) return;

    await RealtimeService.instance.unsubscribeFromConversation(conversationId);
    RealtimeService.instance.onChatMessage = null;
  }

  // ==================== التنظيف ====================
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
