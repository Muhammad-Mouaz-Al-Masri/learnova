// lib/screens/AI/ai.dart

import 'package:flutter/material.dart';
import 'package:learnova/screens/chat/ChatMessageModel.dart';
import 'package:learnova/state_mangment/AI/ai_state.dart';
import 'package:provider/provider.dart';

class AI extends StatefulWidget {
  final int currentUserId; // ✅ نمرر معرف المستخدم

  const AI({super.key, required this.currentUserId});

  @override
  State<AI> createState() => _AIState();
}

class _AIState extends State<AI> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryPurple = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    return ChangeNotifierProvider(
      create: (_) => AIState(currentUserId: widget.currentUserId),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: primaryPurple.withOpacity(0.1),
                child: Icon(
                  Icons.smart_toy_outlined,
                  color: primaryPurple,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'AI Tutor',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          actions: [],
        ),
        body: Column(
          children: [
            Expanded(
              child: Consumer<AIState>(
                builder: (context, state, child) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.error != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'حدث خطأ: ${state.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: textColor),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              // إعادة تحميل المحادثة
                              state.reload();
                            },
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state.messages.isEmpty) {
                    return Center(
                      child: Text(
                        'ابدأ المحادثة مع مساعدك الذكي',
                        style: TextStyle(color: secondaryTextColor),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final message = state.messages[index];
                      // ✅ تحديد إذا كانت الرسالة من الذكاء الاصطناعي أم لا
                      final isAi = message.isAiResponse ?? false;
                      final isMe =
                          !isAi; // المستخدم هو من ليس من الذكاء الاصطناعي
                      return _buildMessageBubble(
                        message: message,
                        isMe: isMe,
                        primaryPurple: primaryPurple,
                        cardColor: cardColor,
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 16,
                top: 8,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: secondaryTextColor,
                      ),
                      onPressed: () {},
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: 'اسأل مساعدك الذكي...',
                          hintStyle: TextStyle(color: secondaryTextColor),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    Consumer<AIState>(
                      builder: (context, state, child) {
                        return GestureDetector(
                          onTap: state.isSending
                              ? null
                              : () {
                                  final text = _controller.text.trim();
                                  if (text.isNotEmpty) {
                                    state.sendMessage(text);
                                    _controller.clear();
                                  }
                                },
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: primaryPurple,
                            child: state.isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble({
    required ChatMessageModel message,
    required bool isMe,
    required Color primaryPurple,
    required Color cardColor,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: primaryPurple.withOpacity(0.1),
              child: Icon(Icons.psychology, color: primaryPurple, size: 18),
            ),
            const SizedBox(width: 8),
          ],

          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // اسم المرسل
                Text(
                  isMe
                      ? (message.senderName.isNotEmpty
                            ? message.senderName
                            : 'You')
                      : 'AI',
                  style: TextStyle(fontSize: 11, color: secondaryTextColor),
                ),

                const SizedBox(height: 4),

                // الرسالة
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isMe
                        ? primaryPurple
                        : const Color.fromARGB(255, 114, 33, 245),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMe ? 16 : 0),
                      bottomRight: Radius.circular(isMe ? 0 : 16),
                    ),
                  ),
                  child: Text(
                    message.body,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
