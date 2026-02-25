class UserModel {
  final String id;
  final String name;
  final String studentId;
  final String department;
  final String year;
  final String? avatarUrl;
  final bool isAdmin;

  const UserModel({
    required this.id,
    required this.name,
    required this.studentId,
    required this.department,
    required this.year,
    this.avatarUrl,
    this.isAdmin = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['full_name'] ?? 'No Name',
      studentId: json['student_id'] ?? '',
      department: json['department'] ?? '',
      year: json['year'] ?? '',
      avatarUrl: json['avatar_url'],
      // Derive isAdmin from the 'role' column in your 'profiles' table
      isAdmin: json['role'] == 'admin',
    );
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? studentId,
    String? department,
    String? year,
    String? avatarUrl,
    bool? isAdmin,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      studentId: studentId ?? this.studentId,
      department: department ?? this.department,
      year: year ?? this.year,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}
