class CompletedActivity {
  final int contentId;
  final String title;
  final String category;
  final DateTime completedAt;

  const CompletedActivity({
    required this.contentId,
    required this.title,
    required this.category,
    required this.completedAt,
  });

  factory CompletedActivity.fromJson(Map<String, dynamic> json) {
    return CompletedActivity(
      contentId: json['content_id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      completedAt: DateTime.parse(json['completed_at'] as String),
    );
  }
}