import 'user_role.dart';

class LoginResponse {
  final String accessToken;
  final String tokenType;
  final UserRole role;
  final String firstName;
  final String lastName;

  const LoginResponse({
    required this.accessToken,
    required this.tokenType,
    required this.role,
    required this.firstName,
    required this.lastName,
  });

  factory LoginResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return LoginResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      role: userRoleFromString(
        json['role'] as String,
      ),
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
    );
  }
}