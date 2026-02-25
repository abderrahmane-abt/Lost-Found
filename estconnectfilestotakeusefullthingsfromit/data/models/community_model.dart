class CommunityModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String color;
  final int members;
  final int posts;
  final bool isJoined;

  CommunityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.members,
    required this.posts,
    required this.isJoined,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    return CommunityModel(
      id: json['id'].toString(),
      name: json['name'] ?? 'Sans nom',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '❓',
      color: json['color'] ?? 'blue',
      members: json['members'] ?? 0,
      posts: json['posts'] ?? 0,
      // This might be calculated elsewhere or joined
      isJoined: json['is_joined'] ?? false,
    );
  }
}