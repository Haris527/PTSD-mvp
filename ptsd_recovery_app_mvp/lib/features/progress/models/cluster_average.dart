class ClusterAverage {
  final String code;
  final String name;
  final int score;
  final int maxScore;

  const ClusterAverage({
    required this.code,
    required this.name,
    required this.score,
    required this.maxScore,
  });

  factory ClusterAverage.fromJson(Map<String, dynamic> json) {
    return ClusterAverage(
      code: json['code'] as String,
      name: json['name'] as String,
      score: json['score'] as int,
      maxScore: json['max_score'] as int,
    );
  }
}