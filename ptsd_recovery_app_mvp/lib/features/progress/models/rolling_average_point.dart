class RollingAveragePoint {
  final DateTime date;
  final double averageScore;

  const RollingAveragePoint({
    required this.date,
    required this.averageScore,
  });

  factory RollingAveragePoint.fromJson(Map<String, dynamic> json) {
    return RollingAveragePoint(
      date: DateTime.parse(json['date'] as String),
      averageScore: (json['average_score'] as num).toDouble(),
    );
  }
}