class ConnectedPatient {
  final int id;
  final String firstName;
  final String lastName;
  final DateTime connectedSince;

  const ConnectedPatient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.connectedSince,
  });

  factory ConnectedPatient.fromJson(Map<String, dynamic> json) {
    return ConnectedPatient(
      id: json['id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      connectedSince: DateTime.parse(json['connected_since'] as String),
    );
  }
}