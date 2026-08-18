import 'package:flutter/material.dart';
import 'package:learnova/core/services/realtime_service.dart';
import 'package:learnova/screens/chat/ChatMessageModel.dart';
import 'package:learnova/screens/chat/ChatRepo.dart';
import 'package:learnova/screens/chat/conversation_model.dart';
import 'dart:convert';

class CourseChatState extends ChangeNotifier {
  final ChatRepo _repo = ChatRepo();
  bool _disposed = false;

  List<ConversationModel> _conversations = [];
  List<ChatMessageModel> _messages = [];
  List<ChatMessageModel> _pinnedMessages = [];

  bool _isLoadingConversations = false;
  bool _isLoadingMessages = false;
  String? _error;

  List<ConversationModel> get conversations => _conversations;
  List<ChatMessageModel> get messages => _messages;
  List<ChatMessageModel> get pinnedMessages => _pinnedMessages;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isLoadingMessages => _isLoadingMessages;
  String? get error => _error;

  int _currentUserId = 0;

  int get currentUserId => _currentUserId;

  void setCurrentUserId(int userId) {
    _currentUserId = userId;
    notifyListeners();
  }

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

  Future<void> loadMessages(int conversationId) async {
    if (_disposed) return;
    _isLoadingMessages = true;
    _error = null;
    notifyListeners();
    try {
      _messages = (await _repo.getMessages(conversationId)).reversed.toList();
      _pinnedMessages = await _repo.getPinnedMessages(conversationId);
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

  Future<void> sendMessage(int conversationId, String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _repo.sendMessage(conversationId: conversationId, body: text);
    } catch (e) {
      debugPrint('❌ sendMessage error: $e');
    }
  }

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

  // ✅ الاستماع للرسائل الجديدة عبر WebSocket
  void listenToMessages(int conversationId) async {
    if (_disposed) return;

    final realtime = RealtimeService.instance;

    try {
      // التأكد من وجود اتصال WebSocket
      await realtime.connect();

      if (_disposed) return;

      realtime.onChatMessage = (channel, data) {
        if (_disposed) return;

        final expectedChannel = 'private-conversation.$conversationId';

        if (channel != expectedChannel) {
          return;
        }

        try {
          dynamic messageData = data;

          // أحيانًا Reverb يعيد data كـ String
          if (messageData is String) {
            messageData = jsonDecode(messageData);
          }

          if (messageData is! Map) {
            debugPrint('❌ Invalid realtime message data: $messageData');
            return;
          }

          final message = ChatMessageModel.fromJson(
            Map<String, dynamic>.from(messageData),
          );

          // التأكد أن الرسالة تخص هذه المحادثة
          if (message.conversationId != conversationId) {
            return;
          }

          // منع التكرار
          final alreadyExists = _messages.any((item) => item.id == message.id);

          if (alreadyExists) {
            debugPrint('⚠️ Message ${message.id} already exists');
            return;
          }

          _messages.add(message);

          debugPrint('✅ New realtime message: ${message.id}');

          notifyListeners();
        } catch (e) {
          debugPrint('❌ Failed to parse incoming message: $e');
        }
      };

      await realtime.subscribeToConversation(conversationId);

      debugPrint('✅ Listening to conversation $conversationId');
    } catch (e) {
      debugPrint('❌ Failed to listen to conversation: $e');
    }
  }

  Future<void> stopListening(int conversationId) async {
    if (_disposed) return;

    await RealtimeService.instance.unsubscribeFromConversation(conversationId);

    RealtimeService.instance.onChatMessage = null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
