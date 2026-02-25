// chat_models.dart

enum MessageType {
  text,
  image,
  video,
  audio,
  file,
  location,
  sticker,
}

enum ChatStatus {
  active,
  archived,
  muted,
  blocked,
}

class ChatModel {
  final String id;
  final String name;
  final String avatar;
  String lastMessage;
  String timestamp;
  int unread;
  bool online;
  ChatStatus status;
  bool isPinned;
  bool isTyping;

  ChatModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.timestamp,
    required this.unread,
    required this.online,
    this.status = ChatStatus.active,
    this.isPinned = false,
    this.isTyping = false,
  });

  ChatModel copyWith({
    String? id,
    String? name,
    String? avatar,
    String? lastMessage,
    String? timestamp,
    int? unread,
    bool? online,
    ChatStatus? status,
    bool? isPinned,
    bool? isTyping,
  }) {
    return ChatModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      lastMessage: lastMessage ?? this.lastMessage,
      timestamp: timestamp ?? this.timestamp,
      unread: unread ?? this.unread,
      online: online ?? this.online,
      status: status ?? this.status,
      isPinned: isPinned ?? this.isPinned,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'lastMessage': lastMessage,
      'timestamp': timestamp,
      'unread': unread,
      'online': online,
      'status': status.toString(),
      'isPinned': isPinned,
      'isTyping': isTyping,
    };
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: json['avatar'] as String,
      lastMessage: json['lastMessage'] as String,
      timestamp: json['timestamp'] as String,
      unread: json['unread'] as int,
      online: json['online'] as bool,
      status: _parseChatStatus(json['status'] as String?),
      isPinned: json['isPinned'] as bool? ?? false,
      isTyping: json['isTyping'] as bool? ?? false,
    );
  }

  static ChatStatus _parseChatStatus(String? status) {
    if (status == null) return ChatStatus.active;
    return ChatStatus.values.firstWhere(
      (e) => e.toString() == status,
      orElse: () => ChatStatus.active,
    );
  }
}

class GroupModel {
  final String id;
  final String name;
  final String avatar;
  String lastMessage;
  String timestamp;
  int unread;
  final int members;
  ChatStatus status;
  bool isPinned;
  String? description;
  List<String>? adminIds;

  GroupModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.timestamp,
    required this.unread,
    required this.members,
    this.status = ChatStatus.active,
    this.isPinned = false,
    this.description,
    this.adminIds,
  });

  GroupModel copyWith({
    String? id,
    String? name,
    String? avatar,
    String? lastMessage,
    String? timestamp,
    int? unread,
    int? members,
    ChatStatus? status,
    bool? isPinned,
    String? description,
    List<String>? adminIds,
  }) {
    return GroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      lastMessage: lastMessage ?? this.lastMessage,
      timestamp: timestamp ?? this.timestamp,
      unread: unread ?? this.unread,
      members: members ?? this.members,
      status: status ?? this.status,
      isPinned: isPinned ?? this.isPinned,
      description: description ?? this.description,
      adminIds: adminIds ?? this.adminIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'lastMessage': lastMessage,
      'timestamp': timestamp,
      'unread': unread,
      'members': members,
      'status': status.toString(),
      'isPinned': isPinned,
      'description': description,
      'adminIds': adminIds,
    };
  }

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: json['avatar'] as String,
      lastMessage: json['lastMessage'] as String,
      timestamp: json['timestamp'] as String,
      unread: json['unread'] as int,
      members: json['members'] as int,
      status: _parseChatStatus(json['status'] as String?),
      isPinned: json['isPinned'] as bool? ?? false,
      description: json['description'] as String?,
      adminIds: (json['adminIds'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );
  }

  static ChatStatus _parseChatStatus(String? status) {
    if (status == null) return ChatStatus.active;
    return ChatStatus.values.firstWhere(
      (e) => e.toString() == status,
      orElse: () => ChatStatus.active,
    );
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String message;
  final String timestamp;
  final bool isMe;
  final MessageType messageType;
  bool isRead;
  String? imageUrl;
  String? videoUrl;
  String? audioUrl;
  String? fileName;
  int? fileSize;
  String? replyToId;
  MessageModel? replyToMessage;
  List<String>? reactions;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.message,
    required this.timestamp,
    required this.isMe,
    required this.messageType,
    this.isRead = false,
    this.imageUrl,
    this.videoUrl,
    this.audioUrl,
    this.fileName,
    this.fileSize,
    this.replyToId,
    this.replyToMessage,
    this.reactions,
  });

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? message,
    String? timestamp,
    bool? isMe,
    MessageType? messageType,
    bool? isRead,
    String? imageUrl,
    String? videoUrl,
    String? audioUrl,
    String? fileName,
    int? fileSize,
    String? replyToId,
    MessageModel? replyToMessage,
    List<String>? reactions,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isMe: isMe ?? this.isMe,
      messageType: messageType ?? this.messageType,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      replyToId: replyToId ?? this.replyToId,
      replyToMessage: replyToMessage ?? this.replyToMessage,
      reactions: reactions ?? this.reactions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'message': message,
      'timestamp': timestamp,
      'isMe': isMe,
      'messageType': messageType.toString(),
      'isRead': isRead,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'audioUrl': audioUrl,
      'fileName': fileName,
      'fileSize': fileSize,
      'replyToId': replyToId,
      'reactions': reactions,
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderAvatar: json['senderAvatar'] as String,
      message: json['message'] as String,
      timestamp: json['timestamp'] as String,
      isMe: json['isMe'] as bool,
      messageType: _parseMessageType(json['messageType'] as String),
      isRead: json['isRead'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      audioUrl: json['audioUrl'] as String?,
      fileName: json['fileName'] as String?,
      fileSize: json['fileSize'] as int?,
      replyToId: json['replyToId'] as String?,
      reactions: (json['reactions'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );
  }

  static MessageType _parseMessageType(String type) {
    return MessageType.values.firstWhere(
      (e) => e.toString() == type,
      orElse: () => MessageType.text,
    );
  }

  bool get hasMedia => imageUrl != null || videoUrl != null || audioUrl != null;
  bool get hasFile => fileName != null;
  bool get hasReactions => reactions != null && reactions!.isNotEmpty;
}