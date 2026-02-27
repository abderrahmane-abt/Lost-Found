enum UserRole { user, admin }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String password; // In a real app, this would be a hash
  final String major;
  final String year;
  final String? avatarUrl;
  final UserRole role;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.major,
    required this.year,
    this.avatarUrl,
    this.role = UserRole.user,
  });

  // For converting to a map to store in SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'password': password,
      'major': major,
      'year': year,
      'avatarUrl': avatarUrl,
      'role': role.name,
    };
  }

  // For creating a UserModel from a map from SQLite
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      fullName: map['fullName'],
      email: map['email'],
      password: map['password'],
      major: map['major'],
      year: map['year'],
      avatarUrl: map['avatarUrl'],
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.user,
      ),
    );
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  // Backwards compatibility for other parts of the app
  bool get isAdmin => role == UserRole.admin;
  String get name => fullName;
  String get department => major;
}
