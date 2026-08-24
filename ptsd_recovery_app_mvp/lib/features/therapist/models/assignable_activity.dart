class AssignableActivity {
  final int id;
  final String title;
  final String category;
  final String instructions;

  const AssignableActivity({
    required this.id,
    required this.title,
    required this.category,
    required this.instructions,
  });

  factory AssignableActivity.fromJson(Map<String, dynamic> json) {
    return AssignableActivity(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      instructions: json['instructions'] as String,
    );
  }
}