import 'package:flutter/material.dart';
import 'package:learnova/Models/messages/chat_Message.dart';

class CourseChatState extends ChangeNotifier {
  // قائمة تجريبية تحتوي على الرسائل الظاهرة في الصورة
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: '1',
      senderName: 'Elena Rodriguez',
      text:
          'Has anyone managed to step the correlation between funnel platforms and conversion evolution discussed in Chapter 4?',
      timestamp: '10:42 AM',
      isMe: false,
    ),
    ChatMessage(
      id: '2',
      senderName: 'Marcus Conn',
      text:
          "I'm quite standard. I'm struggling with the 'Fashion Learning' model application here. It feels like we're missing a practical link.",
      timestamp: '10:45 AM',
      isMe: false,
    ),
    ChatMessage(
      id: '3',
      senderName: 'AI Quiz Summary',
      text:
          "To bridge Elena and Marcus's points, the model in Dynamic Flipping, Chapter 4, argues that low invitation tariffs combined with 'lagged' thoroughly dynamic learning allows the decision tree to align, raising together productivity to occur 12% faster than alternative exposure.",
      timestamp: '10:46 AM',
      isMe: false,
      type: MessageType.aiSummary,
      actionButtons: ['View Diagram', 'Explain More'],
    ),
    ChatMessage(
      id: '4',
      senderName: 'You',
      text:
          'Thanks for the clarification, AI tutor! That makes much more sense. I\'ll check out the linking diagram you mentioned yesterday.',
      timestamp: '10:47 AM',
      isMe: true,
    ),
  ];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  // دالة إرسال رسالة جديدة
  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final newMessage = ChatMessage(
      id: DateTime.now().toString(),
      senderName: 'You',
      text: text,
      timestamp:
          '${TimeOfDay.now().hour}:${TimeOfDay.now().minute.toString().padLeft(2, '0')}',
      isMe: true,
    );

    _messages.add(newMessage);
    notifyListeners(); // إشعار الواجهة لإعادة البناء وعرض الرسالة الجديدة
  }
}
