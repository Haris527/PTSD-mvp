import 'content_item.dart';

class ContentRecommendations {
  final List<ContentItem> items;
  final int filteredCount;
  final int dismissedCount;

  const ContentRecommendations({
    required this.items,
    required this.filteredCount,
    required this.dismissedCount,
  });

  factory ContentRecommendations.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>;

    return ContentRecommendations(
      items: itemsJson
          .map((item) => ContentItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      filteredCount: json['filtered_count'] as int,
      dismissedCount: json['dismissed_count'] as int,
    );
  }
}