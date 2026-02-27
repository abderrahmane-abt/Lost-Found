import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message_model.dart';
import '../models/chat_thread_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class ChatProvider with ChangeNotifier {
  final List<ChatThreadModel> _threads = [];
  static const _uuid = Uuid();

  List<ChatThreadModel> getChatThreadsForUser(String userId) {
    final userThreads = _threads
        .where((thread) => thread.participants.any((p) => p.id == userId))
        .toList();
    userThreads.sort((a, b) => b.lastMessageTimestamp.compareTo(a.lastMessageTimestamp));
    return userThreads;
  }

  ChatThreadModel getOrCreateChatThread({
    required PostModel post,
    required UserModel currentUser,
    required UserModel postAuthor,
  }) {
    // Check if a thread for this post and these users already exists
    try {
      final existingThread = _threads.firstWhere((thread) {
        return thread.post.id == post.id &&
            thread.participants.any((p) => p.id == currentUser.id) &&
            thread.participants.any((p) => p.id == postAuthor.id);
      });
      return existingThread;
    } catch (e) {
      // Create a new thread if not found
      final newThread = ChatThreadModel(
        id: _uuid.v4(),
        post: post,
        participants: [currentUser, postAuthor],
        messages: [
          ChatMessageModel(
            id: _uuid.v4(),
            senderId: currentUser.id,
            text: 'Hello! I\'m interested in your post about "${post.title}".',
            timestamp: DateTime.now(),
          )
        ],
      );

      _threads.add(newThread);
      notifyListeners();
      return newThread;
    }
  }

  void sendMessage({
    required String threadId,
    required String senderId,
    required String text,
  }) {
    final threadIndex = _threads.indexWhere((t) => t.id == threadId);
    if (threadIndex != -1) {
      final message = ChatMessageModel(
        id: _uuid.v4(),
        senderId: senderId,
        text: text,
        timestamp: DateTime.now(),
      );
      _threads[threadIndex].messages.add(message);
      notifyListeners();
    }
  }
}