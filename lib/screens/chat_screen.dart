import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_thread_model.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/user_avatar.dart';

class ChatScreen extends StatefulWidget {
  final ChatThreadModel thread;
  const ChatScreen({super.key, required this.thread});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final currentUser = context.read<UserProvider>().currentUser;
    if (currentUser == null) return;

    context.read<ChatProvider>().sendMessage(
          threadId: widget.thread.id,
          senderId: currentUser.id,
          text: text,
        );

    _messageController.clear();
    // Maybe scroll to bottom
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<UserProvider>().currentUser!;
    final otherUser = widget.thread.getOtherParticipant(currentUser.id);
    // Use a consumer to rebuild only the message list
    final thread = context.watch<ChatProvider>().getChatThreadsForUser(currentUser.id).firstWhere((t) => t.id == widget.thread.id);


    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(user: otherUser, radius: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(otherUser.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(
                    'Re: ${widget.thread.post.title}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true, // To show latest messages at the bottom
              padding: const EdgeInsets.all(16),
              itemCount: thread.messages.length,
              itemBuilder: (context, index) {
                // Since list is reversed, access messages from the end
                final message = thread.messages[thread.messages.length - 1 - index];
                final isMe = message.senderId == currentUser.id;
                return _buildMessageBubble(
                  text: message.text,
                  isMe: isMe,
                  context: context,
                );
              },
            ),
          ),
          _buildMessageComposer(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({required String text, required bool isMe, required BuildContext context}) {
    final alignment = isMe ? Alignment.centerRight : Alignment.centerLeft;
    final color = isMe ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondaryContainer;
    final textColor = isMe ? Colors.white : Theme.of(context).colorScheme.onSecondaryContainer;

    return Container(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text, style: TextStyle(color: textColor)),
      ),
    );
  }

  Widget _buildMessageComposer() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -1),
            blurRadius: 4,
            color: Colors.black.withOpacity(0.05),
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  border: InputBorder.none,
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            IconButton(
              icon: Icon(Icons.send, color: Theme.of(context).colorScheme.primary),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}