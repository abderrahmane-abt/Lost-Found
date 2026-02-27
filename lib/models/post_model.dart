import 'user_model.dart';

// Note: The 'location' field from the database is represented by 'floor' and 'room' in this model.
enum PostType { lost, found }

enum PostStatus { pending, approved, resolved }

class PostModel {
  final String id;
  final PostType type;
  final String title;
  final String description;
  final String floor;
  final String room;
  final String? imageUrl;
  final String? localImagePath;
  final UserModel author;
  final PostStatus status;
  final DateTime timestamp;
  final String? contactInfo;

  const PostModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.floor,
    required this.room,
    this.imageUrl,
    this.localImagePath,
    required this.author,
    required this.status,
    required this.timestamp,
    this.contactInfo,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    // Split location back into floor and room for model consistency
    final locationParts = (json['location'] as String? ?? ' • ').split(' • ');

    return PostModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      floor: locationParts.isNotEmpty ? locationParts[0] : 'N/A',
      room: locationParts.length > 1 ? locationParts[1] : 'N/A',
      imageUrl: json['image_url'],
      // Handle nested author profile if it exists, otherwise create a placeholder
      author: json['author'] != null ? UserModel.fromMap(json['author']) : UserModel(
        id: json['author_id'] ?? 'unknown_author',
        fullName: 'Unknown User',
        email: 'unknown@ucd.ac.ma',
        password: 'password',
        major: 'N/A',
        year: 'N/A',
      ),
      // Parse enums from string
      status: PostStatus.values
          .firstWhere((e) => e.name == json['status'], orElse: () => PostStatus.pending),
      type: PostType.values
          .firstWhere((e) => e.name == json['type'], orElse: () => PostType.lost),
      timestamp: DateTime.parse(json['created_at']),
    );
  }

  PostModel copyWith({
    String? id,
    PostType? type,
    String? title,
    String? description,
    String? floor,
    String? room,
    String? imageUrl,
    String? localImagePath,
    UserModel? author,
    PostStatus? status,
    DateTime? timestamp,
    String? contactInfo,
  }) {
    return PostModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      floor: floor ?? this.floor,
      room: room ?? this.room,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      author: author ?? this.author,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      contactInfo: contactInfo ?? this.contactInfo,
    );
  }

  String get typeLabel => type == PostType.lost ? 'LOST' : 'FOUND';
  String get locationLabel => '$floor • $room';
}
