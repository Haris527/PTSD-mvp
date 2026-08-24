class TriggerSuggestionItem {
  final String label;
  final bool alreadyAdded;

  const TriggerSuggestionItem({
    required this.label,
    required this.alreadyAdded,
  });

  factory TriggerSuggestionItem.fromJson(Map<String, dynamic> json) {
    return TriggerSuggestionItem(
      label: json['label'] as String,
      alreadyAdded: json['already_added'] as bool,
    );
  }
}

class BasedOnCluster {
  final String code;
  final String name;

  const BasedOnCluster({
    required this.code,
    required this.name,
  });

  factory BasedOnCluster.fromJson(Map<String, dynamic> json) {
    return BasedOnCluster(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }
}

class TriggerSuggestions {
  final List<BasedOnCluster> basedOnClusters;
  final List<TriggerSuggestionItem> suggestions;

  const TriggerSuggestions({
    required this.basedOnClusters,
    required this.suggestions,
  });

  factory TriggerSuggestions.fromJson(Map<String, dynamic> json) {
    final basedOnJson = json['based_on_clusters'] as List<dynamic>;
    final suggestionsJson = json['suggestions'] as List<dynamic>;

    return TriggerSuggestions(
      basedOnClusters: basedOnJson
          .map(
            (item) => BasedOnCluster.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      suggestions: suggestionsJson
          .map(
            (item) =>
                TriggerSuggestionItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}