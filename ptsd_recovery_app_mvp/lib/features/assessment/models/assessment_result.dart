import 'cluster_score.dart';

class AssessmentResult {
  final int assessmentId;
  final int totalScore;
  final int maxTotalScore;
  final bool probablePtsd;
  final List<ClusterScore> clusterScores;

  const AssessmentResult({
    required this.assessmentId,
    required this.totalScore,
    required this.maxTotalScore,
    required this.probablePtsd,
    required this.clusterScores,
  });

  factory AssessmentResult.fromJson(
    Map<String, dynamic> json,
  ) {
    final clusterScoresJson =
        json['cluster_scores'] as List<dynamic>;

    return AssessmentResult(
      assessmentId: json['assessment_id'] as int,
      totalScore: json['total_score'] as int,
      maxTotalScore: json['max_total_score'] as int,
      probablePtsd: json['probable_ptsd'] as bool,
      clusterScores: clusterScoresJson
          .map(
            (item) => ClusterScore.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}