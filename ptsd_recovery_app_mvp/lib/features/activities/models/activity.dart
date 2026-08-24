class Activity {
  final int id;
  final String title;
  final String category;
  final String instructions;
  final Map<String, dynamic>? extraData;
  final bool completedToday;

  const Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.instructions,
    this.extraData,
    this.completedToday = false,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      instructions: json['instructions'] as String,
      extraData: json['extra_data'] as Map<String, dynamic>?,
      completedToday: json['completed_today'] as bool? ?? false,
    );
  }
}