class ProfileModel {
  final String id;
  final String fullName;
  final String? avatarUrl;
  final String? major;
  final String? bio;
  final String? year;
  final String? diploma;

  ProfileModel({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.major,
    this.bio,
    this.year,
    this.diploma,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      fullName: json['full_name'] ?? 'Utilisateur Inconnu',
      avatarUrl: json['avatar_url'],
      // Add the new fields, providing null as a default if they don't exist.
      major: json['major'],
      bio: json['bio'],
      year: json['year'],
      diploma: json['diploma'],
    );
  }
}