class TherapistPatient {
  final int patientId;
  final String firstName;
  final String lastName;
  final DateTime connectedSince;

  const TherapistPatient({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    required this.connectedSince,
  });

  factory TherapistPatient.fromJson(Map<String, dynamic> json) {
    return TherapistPatient(
      patientId: json['patient_id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      connectedSince: DateTime.parse(json['connected_since'] as String),
    );
  }
}