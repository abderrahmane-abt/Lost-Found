import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_thread_model.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/user_avatar.dart';

class ChatScreen extends StatefulWidget {
  final ChatThreadModel thread;
  const ChatScreen({super.key, required this.thread});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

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

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUser = context.watch<UserProvider>().currentUser!;
    final otherUser = widget.thread.getOtherParticipant(currentUser.id);
    final thread = context
        .watch<ChatProvider>()
        .getChatThreadsForUser(currentUser.id)
        .firstWhere((t) => t.id == widget.thread.id);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            UserAvatar(user: otherUser, radius: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUser.fullName,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Re: ${widget.thread.post.title}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: thread.messages.length,
              itemBuilder: (context, index) {
                final message =
                    thread.messages[thread.messages.length - 1 - index];
                final isMe = message.senderId == currentUser.id;
                final showAvatar = !isMe &&
                    (index == thread.messages.length - 1 ||
                        thread.messages[thread.messages.length - 2 - index]
                                .senderId ==
                            currentUser.id);
                return _MessageBubble(
                  text: message.text,
                  isMe: isMe,
                  showAvatar: showAvatar,
                  otherUser: otherUser,
                  isDark: isDark,
                );
              },
            ),
          ),
          _MessageComposer(
            controller: _messageController,
            onSend: _sendMessage,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final bool showAvatar;
  final dynamic otherUser;
  final bool isDark;

  const _MessageBubble({
    required this.text,
    required this.isMe,
    required this.showAvatar,
    required this.otherUser,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            UserAvatar(user: otherUser, radius: 14),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe
                    ? AppColors.primary
                    : (isDark ? AppColors.surfaceElevatedDark : AppColors.surface),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
                border: isMe
                    ? null
                    : Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.border),
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: isMe
                      ? Colors.white
                      : (isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageComposer extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isDark;

  const _MessageComposer({
    required this.controller,
    required this.onSend,
    required this.isDark,
  });

  @override
  State<_MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<_MessageComposer> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      final hasText = widget.controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : AppColors.surface,
        border: Border(
          top: BorderSide(
            color: widget.isDark ? AppColors.dividerDark : AppColors.divider,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: widget.isDark
                    ? AppColors.surfaceElevatedDark
                    : AppColors.background,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: widget.isDark
                      ? AppColors.borderDark
                      : AppColors.border,
                ),
              ),
              child: TextField(
                controller: widget.controller,
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Écrire un message…',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: widget.isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiary,
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _hasText ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
              border: _hasText
                  ? null
                  : Border.all(
                      color: widget.isDark
                          ? AppColors.borderDark
                          : AppColors.border,
                    ),
            ),
            child: IconButton(
              onPressed: _hasText ? widget.onSend : null,
              icon: Icon(
                Icons.send_rounded,
                size: 18,
                color: _hasText
                    ? Colors.white
                    : (widget.isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiary),
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
