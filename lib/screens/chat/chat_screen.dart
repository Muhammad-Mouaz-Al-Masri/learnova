// lib/screens/chat/course_chat.dart

import 'package:flutter/material.dart';
import 'package:learnova/screens/chat/ChatMessageModel.dart';
import 'package:learnova/screens/chat/announcements_screen.dart';
import 'package:learnova/screens/chat/pinned_messages_screen.dart';
import 'package:learnova/state_mangment/course_chat_state.dart';
import 'package:provider/provider.dart';

class CourseChat extends StatefulWidget {
  final int conversationId;
  final String title;
  final int? subjectId;
  final String subjectType;
  final int currentUserId; // ✅ معرف المستخدم الحالي

  const CourseChat({
    super.key,
    required this.conversationId,
    required this.title,
    this.subjectId,
    this.subjectType = 'Course',
    required this.currentUserId,
  });

  @override
  State<CourseChat> createState() => _CourseChatState();
}

class _CourseChatState extends State<CourseChat> {
  late final TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();
  int? _highlightedMessageId;
  CourseChatState? _chatState;

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  List<ChatMessageModel> _searchResults = [];
  int _currentSearchIndex = 0;

  final Map<int, GlobalKey> _messageKeys = {};

  void _startSearch() {
    setState(() {
      _isSearching = true;
    });

    _searchController.addListener(_performSearch);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _searchController.text.length,
      );
    });
  }

  void _stopSearch() {
    _searchController.removeListener(_performSearch);

    setState(() {
      _isSearching = false;
      _searchResults.clear();
      _currentSearchIndex = 0;
    });

    _searchController.clear();
  }

  void _performSearch() {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      setState(() {
        _searchResults.clear();
        _currentSearchIndex = 0;
      });
      return;
    }

    final chatState = context.read<CourseChatState>();

    final results = chatState.messages.where((message) {
      return message.body.toLowerCase().contains(query) ||
          message.senderName.toLowerCase().contains(query);
    }).toList();

    setState(() {
      _searchResults = results;
      _currentSearchIndex = results.isEmpty ? 0 : 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatState = context.read<CourseChatState>();
      _chatState!.setCurrentUserId(widget.currentUserId);
      _chatState!.loadMessages(widget.conversationId);
      _chatState!.listenToMessages(widget.conversationId);

      // ✅ تحميل الإعلانات إذا كان لدينا subjectId (courseId)
      if (widget.subjectId != null) {
        _chatState!.loadAnnouncements(widget.subjectId!);
      }
    });
  }

  @override
  void dispose() {
    _chatState?.stopListening(widget.conversationId);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToMessage(ChatMessageModel message) {
    final key = _messageKeys[message.id];

    if (key == null) return;

    setState(() {
      _highlightedMessageId = message.id;
    });

    final context = key.currentContext;

    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
    }

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _highlightedMessageId = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = context.watch<CourseChatState>();

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: const BackButton(color: Colors.black),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.black, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search messages...',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  border: InputBorder.none,
                ),
              )
            : Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
        actions: [
          if (!_isSearching)
            IconButton(
              icon: const Icon(Icons.search, color: Colors.black),
              onPressed: _startSearch,
            ),
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.black),
              onPressed: _stopSearch,
            ),
          // ✅ زر الإعلانات (بدلاً من push_pin)
          IconButton(
            icon: const Icon(Icons.campaign, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AnnouncementsScreen(
                    announcements: chatState.announcements,
                  ),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onSelected: (value) {
              if (value == 'complaint') _showComplaintDialog(context);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'complaint',
                child: Row(
                  children: [
                    Icon(
                      Icons.report_gmailerrorred_outlined,
                      color: Colors.red,
                    ),
                    SizedBox(width: 8),
                    Text('Complaint'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchResultsInfo(),
          if (chatState.pinnedMessages.isNotEmpty)
            _buildPinnedMessagesBanner(chatState.pinnedMessages),
          if (chatState.isLoadingMessages)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (chatState.error != null)
            Expanded(child: Center(child: Text('Error: ${chatState.error}')))
          else
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: chatState.messages.length,
                itemBuilder: (context, index) {
                  final message = chatState.messages[index];
                  final isHighlighted = _highlightedMessageId == message.id;
                  final key = _messageKeys.putIfAbsent(
                    message.id,
                    () => GlobalKey(),
                  );

                  return Container(
                    key: key,
                    child: _buildMessageBubble(
                      message,
                      isHighlighted: isHighlighted,
                    ),
                  );
                },
              ),
            ),
          _buildMessageInput(context, _controller),
        ],
      ),
    );
  }

  Widget _buildPinnedMessagesBanner(List<ChatMessageModel> pinned) {
    return InkWell(
      onTap: () => _scrollToMessage(pinned.first),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: const Color(0xFFFFF8E1),
        child: Row(
          children: [
            const Icon(Icons.push_pin, size: 16, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pinned.first.body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ),
            Text(
              '${pinned.length}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    ChatMessageModel message, {
    bool isHighlighted = false,
  }) {
    final currentUserId = context.read<CourseChatState>().currentUserId;
    final isMe = message.userId == currentUserId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundImage: message.senderAvatarUrl != null
                  ? NetworkImage(message.senderAvatarUrl!)
                  : null,
              backgroundColor: Colors.grey.shade300,
              child: message.senderAvatarUrl == null
                  ? const Icon(Icons.person, size: 18, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Text(
                    message.senderName.isNotEmpty ? message.senderName : '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? Colors.yellow.withOpacity(0.3)
                        : (isMe ? const Color(0xFF6200EE) : Colors.white),
                    border: isHighlighted
                        ? Border.all(color: Colors.orange, width: 2)
                        : (isMe
                              ? null
                              : Border.all(color: Colors.grey.shade200)),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(12),
                      topRight: const Radius.circular(12),
                      bottomLeft: Radius.circular(isMe ? 12 : 0),
                      bottomRight: Radius.circular(isMe ? 0 : 12),
                    ),
                  ),
                  child: Text(
                    message.body,
                    style: TextStyle(
                      color: isHighlighted
                          ? Colors.black
                          : (isMe ? Colors.white : Colors.black87),
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => context.read<CourseChatState>().toggleLike(
                        message.id,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            message.isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 14,
                            color: message.isLiked ? Colors.red : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${message.likesCount}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      message.createdAt,
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                    if (isMe)
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          size: 14,
                          color: Colors.grey,
                        ),
                        onPressed: () => _showEditMessageDialog(message),
                      ),
                    // ✅ زر pin بجانب الرسائل المثبتة
                    if (message.isPinned)
                      IconButton(
                        icon: const Icon(
                          Icons.push_pin,
                          size: 14,
                          color: Colors.orange,
                        ),
                        onPressed: () {
                          final chatState = context.read<CourseChatState>();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PinnedMessagesScreen(
                                pinnedMessages: chatState.pinnedMessages,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            const CircleAvatar(
              radius: 12,
              backgroundColor: Color(0xFF6200EE),
              child: Icon(Icons.check, size: 12, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageInput(
    BuildContext context,
    TextEditingController controller,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add, color: Colors.grey),
              onPressed: () {},
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF6200EE),
              radius: 20,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 18),
                onPressed: () {
                  final text = controller.text.trim();
                  if (text.isNotEmpty) {
                    context.read<CourseChatState>().sendMessage(
                      widget.conversationId,
                      text,
                    );
                    controller.clear();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditMessageDialog(ChatMessageModel message) {
    final controller = TextEditingController(text: message.body);
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Message'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newBody = controller.text.trim();
                if (newBody.isNotEmpty) {
                  await context.read<CourseChatState>().editMessage(
                    messageId: message.id,
                    newBody: newBody,
                  );
                  if (context.mounted) Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchResultsInfo() {
    if (!_isSearching) {
      return const SizedBox.shrink();
    }

    if (_searchController.text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    if (_searchResults.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: Colors.white,
        child: const Text(
          'No messages found',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          Text(
            '${_currentSearchIndex + 1}/${_searchResults.length}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up),
            onPressed: _goToPreviousSearchResult,
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down),
            onPressed: _goToNextSearchResult,
          ),
        ],
      ),
    );
  }

  void _goToNextSearchResult() {
    if (_searchResults.isEmpty) return;

    setState(() {
      _currentSearchIndex = (_currentSearchIndex + 1) % _searchResults.length;
    });

    _scrollToMessage(_searchResults[_currentSearchIndex]);
  }

  void _goToPreviousSearchResult() {
    if (_searchResults.isEmpty) return;

    setState(() {
      _currentSearchIndex =
          (_currentSearchIndex - 1 + _searchResults.length) %
          _searchResults.length;
    });

    _scrollToMessage(_searchResults[_currentSearchIndex]);
  }

  void _showComplaintDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Submit a Complaint'),
          content: TextField(
            controller: controller,
            maxLines: 4,
            minLines: 3,
            decoration: const InputDecoration(
              hintText: 'Write your complaint here...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please write your complaint'),
                    ),
                  );
                  return;
                }
                Navigator.pop(dialogContext);
                bool success = false;
                final state = context.read<CourseChatState>();
                if (widget.subjectId != null) {
                  final newId = await state.createComplaintAndSend(
                    complaintText: text,
                    subjectType: widget.subjectType,
                    subjectId: widget.subjectId!,
                  );
                  success = newId != null;
                } else {
                  final newId = await state.createGeneralComplaint(
                    complaintText: text,
                  );
                  success = newId != null;
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Complaint sent successfully'
                            : 'Failed to send complaint',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }
}
