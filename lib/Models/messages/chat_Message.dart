enum MessageType { text, aiSummary }

class ChatMessage {
  final String id;
  final String senderName;
  final String text;
  final String timestamp;
  final bool isMe;
  final MessageType type;
  final List<String>?
  actionButtons; // للأزرار الخاصة بالذكاء الاصطناعي مثل "View Diagram"

  ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isMe,
    this.type = MessageType.text,
    this.actionButtons,
  });
}
