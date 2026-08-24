class AssignedActivityItem {
  final int id;
  final int contentId;
  final String title;
  final String category;
  final String? note;
  final DateTime assignedAt;
  final bool completed;

  const AssignedActivityItem({
    required this.id,
    required this.contentId,
    required this.title,
    required this.category,
    this.note,
    required this.assignedAt,
    required this.completed,
  });

  factory AssignedActivityItem.fromJson(Map<String, dynamic> json) {
    return AssignedActivityItem(
      id: json['id'] as int,
      contentId: json['content_id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      note: json['note'] as String?,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
      completed: json['completed'] as bool,
    );
  }
}