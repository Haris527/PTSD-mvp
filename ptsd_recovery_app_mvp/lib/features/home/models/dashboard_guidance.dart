class NextAction {
  final String type;
  final String title;
  final String description;

  const NextAction({
    required this.type,
    required this.title,
    required this.description,
  });

  factory NextAction.fromJson(Map<String, dynamic> json) {
    return NextAction(
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
    );
  }
}

class DashboardGuidance {
  final bool isFirstTime;
  final NextAction? nextAction;

  const DashboardGuidance({
    required this.isFirstTime,
    this.nextAction,
  });

  factory DashboardGuidance.fromJson(Map<String, dynamic> json) {
    final nextActionJson = json['next_action'];

    return DashboardGuidance(
      isFirstTime: json['is_first_time'] as bool,
      nextAction: nextActionJson != null
          ? NextAction.fromJson(nextActionJson as Map<String, dynamic>)
          : null,
    );
  }
}