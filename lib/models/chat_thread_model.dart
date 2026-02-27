import 'post_model.dart';
import 'user_model.dart';
import 'chat_message_model.dart';

class ChatThreadModel {
  final String id;
  final List<UserModel> participants;
  final PostModel post;
  final List<ChatMessageModel> messages;

  ChatThreadModel({
    required this.id,
    required this.participants,
    required this.post,
    required this.messages,
  });

  UserModel getOtherParticipant(String currentUserId) {
    return participants.firstWhere((user) => user.id != currentUserId);
  }

  DateTime get lastMessageTimestamp => messages.isNotEmpty ? messages.last.timestamp : post.timestamp;
}