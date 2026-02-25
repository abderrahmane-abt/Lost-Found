import 'profile_model.dart';

class ChatRoomModel {
  final String id;
  final ProfileModel otherParticipant;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;

  ChatRoomModel({
    required this.id,
    required this.otherParticipant,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unreadCount,
  });

  // This model is constructed within the ApiService due to the complexity of the required joins.
}