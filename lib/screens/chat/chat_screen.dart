import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../../services/database_service.dart';
import '../../utils/constants.dart';
import '../../models/user_model.dart';
import 'package:intl/intl.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String otherUserId;

  const ChatScreen({super.key, required this.otherUserId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  User? _otherUser;
  List<ChatMessage> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChatData();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadChatData() async {
    try {
      final databaseService = DatabaseService();
      final otherUser = await databaseService.getUser(widget.otherUserId);

      final currentUser = ref.read(userNotifierProvider).currentUser;
      if (currentUser == null) {
        throw Exception('Current user not found');
      }

      final messagesData = await databaseService.getChatMessages(
        currentUser.id,
        widget.otherUserId,
      );

      final messages = messagesData.map((data) => ChatMessage(
        id: data['id'],
        senderId: data['sender_id'],
        receiverId: data['receiver_id'],
        message: data['message'],
        timestamp: DateTime.parse(data['timestamp']),
      )).toList();

      if (!mounted) return;
      setState(() {
        _otherUser = otherUser;
        _messages = messages;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      setState(() => _isLoading = false);
      messenger?.showSnackBar(
        SnackBar(
          content: Text('Error loading chat: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final currentUser = ref.read(userNotifierProvider).currentUser;
    if (currentUser == null) return;

    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUser.id,
      receiverId: widget.otherUserId,
      message: _messageController.text.trim(),
      timestamp: DateTime.now(),
    );

    setState(() => _messages.add(newMessage));
    _messageController.clear();
    _scrollToBottom();

    try {
      final databaseService = DatabaseService();
      await databaseService.saveMessage({
        'sender_id': newMessage.senderId,
        'receiver_id': newMessage.receiverId,
        'message': newMessage.message,
        'timestamp': newMessage.timestamp.toIso8601String(),
      });
    } catch (e) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(
          content: Text('Error sending message: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_otherUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Center(child: Text('User not found')),
      );
    }

    final currentUser = ref.watch(userNotifierProvider).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary,
              child: _otherUser!.profilePhotoUrl != null
                  ? ClipOval(
                      child: Image.network(
                        _otherUser!.profilePhotoUrl!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                    )
                  : const Icon(Icons.person, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _otherUser!.fullName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    _otherUser!.userType == UserType.alumni ? 'Alumni' : 'Student',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isMe = message.senderId == currentUser?.id;
                return _buildMessageBubble(message, isMe);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Clear chat history'),
            onTap: () {
              Navigator.pop(context);
              _showClearChatConfirmation();
            },
          ),
          ListTile(
            leading: const Icon(Icons.block),
            title: const Text('Block user'),
            onTap: () {
              Navigator.pop(context);
              _showBlockUserConfirmation();
            },
          ),
          ListTile(
            leading: const Icon(Icons.report),
            title: const Text('Report user'),
            onTap: () {
              Navigator.pop(context);
              _showReportUserDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(51),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _sendMessage,
            icon: const Icon(Icons.send),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: _otherUser!.profilePhotoUrl != null
                  ? ClipOval(
                      child: Image.network(
                        _otherUser!.profilePhotoUrl!,
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 16),
                      ),
                    )
                  : const Icon(Icons.person, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primary : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.message,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(message.timestamp),
                    style: TextStyle(
                      color: isMe ? Colors.white70 : Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearChatConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat History'),
        content: const Text('Are you sure you want to clear the chat history? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final currentUser = ref.read(userNotifierProvider).currentUser;
              if (currentUser == null) return;
              final databaseService = DatabaseService();
              await databaseService.deleteChatMessages(currentUser.id, widget.otherUserId);
              if (!mounted) return;
              setState(() => _messages = []);
              if (!mounted) return;
              if (!mounted) return;
              final messenger = ScaffoldMessenger.maybeOf(context);
              messenger?.showSnackBar(const SnackBar(content: Text('Chat history cleared')));
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showBlockUserConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User'),
        content: Text('Are you sure you want to block ${_otherUser?.fullName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final currentUser = ref.read(userNotifierProvider).currentUser;
              if (currentUser == null) return;
              final databaseService = DatabaseService();
              await databaseService.blockUser(currentUser.id, widget.otherUserId);
              await databaseService.deleteChatMessages(currentUser.id, widget.otherUserId);
              if (!mounted) return;
              setState(() => _messages = []);
              if (!mounted) return;
              final messenger = ScaffoldMessenger.maybeOf(context);
              messenger?.showSnackBar(const SnackBar(content: Text('User blocked')));
              Navigator.of(context).pop();
            },
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _showReportUserDialog() {
    final reportReasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for reporting this user:'),
            const SizedBox(height: 16),
            TextField(
              controller: reportReasonController,
              decoration: const InputDecoration(hintText: 'Enter reason', border: OutlineInputBorder()),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final reason = reportReasonController.text.trim();
              if (reason.isEmpty) {
                final messenger = ScaffoldMessenger.maybeOf(context);
                messenger?.showSnackBar(const SnackBar(content: Text('Please provide a reason')));
                return;
              }
              Navigator.pop(context);
              if (!mounted) return;
              final messenger = ScaffoldMessenger.maybeOf(context);
              messenger?.showSnackBar(const SnackBar(content: Text('User reported')));
              // TODO: Implement actual report logic here
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String message;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
  });
}