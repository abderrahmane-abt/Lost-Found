class ScheduleModel {
  final String subject;
  final String room;
  final String professor;
  final String startTime;
  final String endTime;
  final int dayIndex; // 0 for Monday, etc.

  ScheduleModel({
    required this.subject,
    required this.room,
    required this.professor,
    required this.startTime,
    required this.endTime,
    required this.dayIndex,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      subject: json['subject'] ?? 'N/A',
      room: json['room'] ?? 'N/A',
      professor: json['professor'] ?? 'N/A',
      startTime: json['start_time'] ?? '00:00',
      endTime: json['end_time'] ?? '00:00',
      dayIndex: json['day_index'] ?? 0,
    );
  }
}
