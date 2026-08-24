class ContentItem {
  final int id;
  final String title;
  final String category;
  final String instructions;
  final Map<String, dynamic>? extraData;

  const ContentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.instructions,
    this.extraData,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      instructions: json['instructions'] as String,
      extraData: json['extra_data'] as Map<String, dynamic>?,
    );
  }
}