import 'rolling_average_point.dart';
import 'severity_point.dart';

class ProgressDashboard {
  final String period;
  final DateTime startDate;
  final DateTime endDate;
  final List<SeverityPoint> severityTrend;
  final List<RollingAveragePoint> rollingAverage;
  final int activityCompletionCount;
  final Map<String, int> activityCompletionByCategory;

  const ProgressDashboard({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.severityTrend,
    required this.rollingAverage,
    required this.activityCompletionCount,
    required this.activityCompletionByCategory,
  });

  factory ProgressDashboard.fromJson(Map<String, dynamic> json) {
    final severityJson = json['severity_trend'] as List<dynamic>;
    final rollingJson = json['rolling_average'] as List<dynamic>;
    final byCategoryJson =
        json['activity_completion_by_category'] as Map<String, dynamic>;

    return ProgressDashboard(
      period: json['period'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      severityTrend: severityJson
          .map(
            (item) => SeverityPoint.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      rollingAverage: rollingJson
          .map(
            (item) =>
                RollingAveragePoint.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      activityCompletionCount: json['activity_completion_count'] as int,
      activityCompletionByCategory: byCategoryJson.map(
        (key, value) => MapEntry(key, value as int),
      ),
    );
  }
}