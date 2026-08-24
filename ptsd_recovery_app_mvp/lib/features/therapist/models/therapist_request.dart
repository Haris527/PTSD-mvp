class TherapistRequest {
  final int id;
  final String patientFirstName;
  final String patientLastName;
  final String status;
  final DateTime createdAt;

  const TherapistRequest({
    required this.id,
    required this.patientFirstName,
    required this.patientLastName,
    required this.status,
    required this.createdAt,
  });

  factory TherapistRequest.fromJson(Map<String, dynamic> json) {
    return TherapistRequest(
      id: json['id'] as int,
      patientFirstName: json['patient_first_name'] as String,
      patientLastName: json['patient_last_name'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}