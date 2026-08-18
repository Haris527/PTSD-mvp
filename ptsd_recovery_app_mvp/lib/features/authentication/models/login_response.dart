import 'user_role.dart';

class LoginResponse {
  final String accessToken;
  final String tokenType;
  final UserRole role;

  const LoginResponse({
    required this.accessToken,
    required this.tokenType,
    required this.role,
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
    );
  }
}