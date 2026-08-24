class AssessmentHistoryItem {
  final int id;
  final int totalScore;
  final int maxTotalScore;
  final bool probablePtsd;
  final DateTime completedAt;

  const AssessmentHistoryItem({
    required this.id,
    required this.totalScore,
    required this.maxTotalScore,
    required this.probablePtsd,
    required this.completedAt,
  });

  factory AssessmentHistoryItem.fromJson(Map<String, dynamic> json) {
    return AssessmentHistoryItem(
      id: json['id'] as int,
      totalScore: json['total_score'] as int,
      maxTotalScore: json['max_total_score'] as int,
      probablePtsd: json['probable_ptsd'] as bool,
      completedAt: DateTime.parse(json['completed_at'] as String),
    );
  }
}