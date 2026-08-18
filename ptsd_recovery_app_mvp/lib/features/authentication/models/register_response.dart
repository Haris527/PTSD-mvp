class RegisterResponse {
  final String userId;
  final String message;

  const RegisterResponse({
    required this.userId,
    required this.message,
  });

  factory RegisterResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return RegisterResponse(
      userId: json['id'].toString(),
      message: json['message']?.toString() ??
          'Account created successfully',
    );
  }
}