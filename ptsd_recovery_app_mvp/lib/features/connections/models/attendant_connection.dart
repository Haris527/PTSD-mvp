class AttendantConnection {
  final int id;
  final String firstName;
  final String lastName;
  final DateTime createdAt;

  const AttendantConnection({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.createdAt,
  });

  factory AttendantConnection.fromJson(Map<String, dynamic> json) {
    return AttendantConnection(
      id: json['id'] as int,
      firstName: json['attendant_first_name'] as String,
      lastName: json['attendant_last_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}