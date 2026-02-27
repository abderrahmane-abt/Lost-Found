import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/user_avatar.dart';
import 'chat_screen.dart';

class ChatsListScreen extends StatelessWidget {
  const ChatsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<UserProvider>().currentUser;
    if (currentUser == null) {
      return const Center(child: Text('Please log in to see your chats.'));
    }

    final chatProvider = context.watch<ChatProvider>();
    final threads = chatProvider.getChatThreadsForUser(currentUser.id);

    if (threads.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No Chats Yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'Start a conversation by responding to a "Lost" or "Found" post.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: threads.length,
      itemBuilder: (context, index) {
        final thread = threads[index];
        final otherUser = thread.getOtherParticipant(currentUser.id);
        final lastMessage = thread.messages.last;

        return ListTile(
          leading: UserAvatar(user: otherUser, radius: 24),
          title: Text(otherUser.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            '${lastMessage.senderId == currentUser.id ? "You: " : ""}${lastMessage.text}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            timeago.format(lastMessage.timestamp, locale: 'en_short'),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChatScreen(thread: thread),
            ));
          },
        );
      },
    );
  }
}