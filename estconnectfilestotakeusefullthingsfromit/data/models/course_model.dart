class CourseModel {
  final String id;
  final String code;
  final String title;
  final String professor;
  final String hours;
  final int credits;
  final int progress; // 0-100
  final String status; // 'active', 'completed', 'upcoming'
  final String nextClass;
  final List<String> targetMajors; // e.g. ["Génie Informatique", "Génie Électrique"]

  CourseModel({
    required this.id,
    required this.code,
    required this.title,
    required this.professor,
    required this.hours,
    required this.credits,
    required this.progress,
    required this.status,
    required this.nextClass,
    required this.targetMajors, 
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'].toString(),
      code: json['code'] ?? 'N/A',
      title: json['title'] ?? 'Sans titre',
      professor: json['professor'] ?? 'N/A',
      hours: json['hours']?.toString() ?? '0h',
      credits: json['credits'] ?? 0,
      progress: json['progress'] ?? 0,
      status: json['status'] ?? 'upcoming',
      nextClass: json['next_class'] ?? '',
      // Ensure target_majors is handled as a list of strings
      targetMajors: List<String>.from(json['target_majors'] ?? []),
    );
  }
}
