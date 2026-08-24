class Trigger {
  final int id;
  final String label;
  final String? note;
  final DateTime createdAt;

  const Trigger({
    required this.id,
    required this.label,
    this.note,
    required this.createdAt,
  });

  factory Trigger.fromJson(Map<String, dynamic> json) {
    return Trigger(
      id: json['id'] as int,
      label: json['label'] as String,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}