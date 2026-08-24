import 'cluster_average.dart';

class SeverityPoint {
  final DateTime date;
  final int totalScore;
  final int maxTotalScore;
  final List<ClusterAverage> clusterScores;

  const SeverityPoint({
    required this.date,
    required this.totalScore,
    required this.maxTotalScore,
    required this.clusterScores,
  });

  factory SeverityPoint.fromJson(Map<String, dynamic> json) {
    final clusterJson = json['cluster_scores'] as List<dynamic>;

    return SeverityPoint(
      date: DateTime.parse(json['date'] as String),
      totalScore: json['total_score'] as int,
      maxTotalScore: json['max_total_score'] as int,
      clusterScores: clusterJson
          .map(
            (item) => ClusterAverage.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}