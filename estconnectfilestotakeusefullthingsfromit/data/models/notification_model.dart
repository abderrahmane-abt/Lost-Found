enum NotificationType { 
  like, 
  comment, 
  follow, 
  announcement,
  friendRequest,
  exam,
  course,
  event,
  group,
  achievement,
  settings, system
}

class NotificationModel {
  final String id;
  final String content;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? timestamp;
  final bool? isActionable;
  final String? userAvatar;
  final String? userName;
  final String message;

  NotificationModel({
    required this.id,
    required this.content,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.timestamp,
    this.isActionable,
    this.userAvatar,
    this.userName,
    this.message = '',
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      content: json['content'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.announcement,
      ),
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
      isActionable: json['is_actionable'] as bool?,
      userAvatar: json['user_avatar'] as String?,
      userName: json['user_name'] as String?,
      message: json['message'] ?? '',
    );
  }
}