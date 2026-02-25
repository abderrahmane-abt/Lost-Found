class ClubModel {
  final String id;
  final String name;
  final String logo; // Asset path or URL
  final String coverImage; // URL for the details header
  final int members;
  final String description;
  final String category; // e.g., "Tech", "Sport", "Gaming"
  final String color; // 'blue', 'red', 'purple', etc.
  bool isJoined; // Mutable for the UI state

  ClubModel({
    required this.id,
    required this.name,
    required this.logo,
    required this.coverImage,
    required this.members,
    required this.description,
    required this.category,
    required this.color,
    this.isJoined = false,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) {
    return ClubModel(
      id: json['id'].toString(),
      name: json['name'] ?? 'Sans nom',
      // Use logo_url from DB, provide a fallback asset
      logo: json['logo_url'] ?? 'assets/images/profile.png',
      // Assuming cover_image_url, provide a fallback
      coverImage: json['cover_image_url'] ?? '',
      members: json['member_count'] ?? 0,
      description: json['description'] ?? '',
      category: json['category'] ?? 'Général',
      color: json['color_theme'] ?? 'blue',
      isJoined: json['is_joined'] ?? false, // This might be calculated elsewhere
    );
  }
}

class ClubPostModel {
  final String id;
  final String authorName;
  final String authorAvatar;
  final String date;
  final String content;
  final String? imageUrl;
  final int likes;
  final int comments;

  ClubPostModel({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.date,
    required this.content,
    this.imageUrl,
    this.likes = 0,
    this.comments = 0,
  });
}

class ClubMemberModel {
  final String id;
  final String name;
  final String avatar;
  final String role; // e.g., "President", "Member"

  ClubMemberModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.role,
  });
}