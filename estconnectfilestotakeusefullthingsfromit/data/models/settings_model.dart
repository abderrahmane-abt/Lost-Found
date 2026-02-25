import '../../core/enums/user_role.dart';

class UserSettingsModel {
  final String id;
  final String fullName;
  final String bio;
  final String major;
  final String year;
  final String diploma;
  final String apogee;
  final String email;
  final String birthDate;
  final String address;
  final String avatarUrl;
  final UserRole role;
  final bool isFirstTime;
  final String gender;

  UserSettingsModel({
    required this.id,
    required this.fullName,
    required this.bio,
    required this.major,
    required this.year,
    required this.diploma,
    required this.apogee,
    required this.email,
    required this.birthDate,
    required this.address,
    required this.avatarUrl,
    required this.role,
    this.isFirstTime = true,
    this.gender = 'Autre',
  });
  
  // Helper getters
  bool get canEditAcademic => role == UserRole.majorChef || role == UserRole.admin;
  bool get canManageApp => role == UserRole.admin;
}