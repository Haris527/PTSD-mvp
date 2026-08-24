class TherapistListItem {
  final int id;
  final String firstName;
  final String lastName;
  final String? specialty;
  final String? bio;
  final String? connectionStatus;

  const TherapistListItem({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.specialty,
    this.bio,
    this.connectionStatus,
  });

  factory TherapistListItem.fromJson(Map<String, dynamic> json) {
    return TherapistListItem(
      id: json['id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      specialty: json['specialty'] as String?,
      bio: json['bio'] as String?,
      connectionStatus: json['connection_status'] as String?,
    );
  }
}