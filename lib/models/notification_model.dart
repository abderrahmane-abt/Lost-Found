enum NotificationType { postApproved, newChatMessage }

class NotificationModel {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String? relatedId; // e.g., postId or threadId

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    this.relatedId,
  });

  NotificationModel copyWith({
    bool? isRead,
  }) {
    return NotificationModel(
      id: id, type: type, title: title, body: body, timestamp: timestamp,
      isRead: isRead ?? this.isRead, relatedId: relatedId,);
  }
}