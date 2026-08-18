enum UserRole {
  patient,
  therapist,
  attendant,
  admin,
}

UserRole userRoleFromString(String value) {
  switch (value.toLowerCase()) {
    case 'patient':
      return UserRole.patient;

    case 'therapist':
      return UserRole.therapist;

    case 'attendant':
      return UserRole.attendant;

    case 'admin':
      return UserRole.admin;

    default:
      throw Exception('Unknown user role: $value');
  }
}