class AnnouncementModel {
  final int id;
  final String content;
  final List<String>? targetMajors;
  final DateTime createdAt;

  AnnouncementModel({
    required this.id,
    required this.content,
    this.targetMajors,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'],
      content: json['content'] ?? '',
      targetMajors: json['target_majors'] == null ? null : List<String>.from(json['target_majors']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}