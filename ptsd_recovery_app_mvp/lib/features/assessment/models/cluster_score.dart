class ClusterScore {
  final String code;
  final String name;
  final String description;
  final int score;
  final int maxScore;

  const ClusterScore({
    required this.code,
    required this.name,
    required this.description,
    required this.score,
    required this.maxScore,
  });

  factory ClusterScore.fromJson(
    Map<String, dynamic> json,
  ) {
    return ClusterScore(
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      score: json['score'] as int,
      maxScore: json['max_score'] as int,
    );
  }
}