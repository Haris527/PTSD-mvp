class PatientAssignedActivity {
  final int id;
  final int contentId;
  final String title;
  final String category;
  final String instructions;
  final Map<String, dynamic>? extraData;
  final String? note;
  final String therapistFirstName;
  final String therapistLastName;
  final DateTime assignedAt;
  final bool completed;

  const PatientAssignedActivity({
    required this.id,
    required this.contentId,
    required this.title,
    required this.category,
    required this.instructions,
    this.extraData,
    this.note,
    required this.therapistFirstName,
    required this.therapistLastName,
    required this.assignedAt,
    required this.completed,
  });

  factory PatientAssignedActivity.fromJson(Map<String, dynamic> json) {
    return PatientAssignedActivity(
      id: json['id'] as int,
      contentId: json['content_id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      instructions: json['instructions'] as String,
      extraData: json['extra_data'] as Map<String, dynamic>?,
      note: json['note'] as String?,
      therapistFirstName: json['therapist_first_name'] as String,
      therapistLastName: json['therapist_last_name'] as String,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
      completed: json['completed'] as bool,
    );
  }
}