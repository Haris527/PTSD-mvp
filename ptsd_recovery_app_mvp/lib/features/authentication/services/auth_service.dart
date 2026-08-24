import '../models/forgot_password_request.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';
import '../models/reset_password_request.dart';
import '../../../core/network/api_client.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService({
    ApiClient? apiClient,
  }) : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            );

  Future<LoginResponse> login(
    LoginRequest request,
  ) async {
    final response = await _apiClient.post(
      '/auth/login',
      {
        'email': request.email,
        'password': request.password,
      },
    );

    return LoginResponse.fromJson(response);
  }

  Future<RegisterResponse> register(
    RegisterRequest request,
  ) async {
    final response = await _apiClient.post(
      '/auth/register',
      {
        'first_name': request.firstName,
        'last_name': request.lastName,
        'email': request.email,
        'password': request.password,
        'role': 'patient',
      },
    );

    return RegisterResponse.fromJson(response);
  }

  Future<String> forgotPassword(
    ForgotPasswordRequest request,
  ) async {
    final response = await _apiClient.post(
      '/auth/forgot-password',
      {
        'email': request.email,
      },
    );

    return response['message']?.toString() ??
        'If this email is registered, a reset code has been sent.';
  }

  Future<String> resetPassword(
    ResetPasswordRequest request,
  ) async {
    final response = await _apiClient.post(
      '/auth/reset-password',
      {
        'email': request.email,
        'code': request.code,
        'new_password': request.newPassword,
      },
    );

    return response['message']?.toString() ??
        'Password has been reset successfully.';
  }
}