import '../../core/enums/user_role.dart';

class RoleAssignmentModel {
  final String id;
  final String title;
  final String? majorContext;
  final UserRole requiredRole;
  final String? assignedUserId;
  final String? assignedUserName;
  final String? assignedUserAvatar;

  RoleAssignmentModel({
    required this.id,
    required this.title,
    this.majorContext,
    required this.requiredRole,
    this.assignedUserId,
    this.assignedUserName,
    this.assignedUserAvatar,
  });

  // Factory to construct from a map, typically from Supabase
  factory RoleAssignmentModel.fromMap(Map<String, dynamic> map, Map<String, dynamic>? profileMap) {
    return RoleAssignmentModel(
      id: map['id'].toString(),
      title: map['title'] ?? 'Sans titre',
      majorContext: map['major_context'],
      requiredRole: _parseUserRole(map['required_role']),
      assignedUserId: map['assigned_user_id'],
      assignedUserName: profileMap?['full_name'],
      assignedUserAvatar: profileMap?['avatar_url'],
    );
  }

  static UserRole _parseUserRole(String? roleString) {
    if (roleString == null) return UserRole.student;
    return UserRole.values.firstWhere(
        (role) => role.name.toLowerCase() == roleString.toLowerCase(),
        orElse: () => UserRole.student);
  }
}