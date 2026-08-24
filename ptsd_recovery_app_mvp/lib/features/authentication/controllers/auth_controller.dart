import '../models/forgot_password_request.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';
import '../models/reset_password_request.dart';
import '../services/auth_service.dart';
import '../../../core/storage/secure_storage_service.dart';

class AuthController {
  final AuthService _authService;
  final SecureStorageService _storageService;

  AuthController(
    this._authService, {
    SecureStorageService? storageService,
  }) : _storageService =
            storageService ?? const SecureStorageService();

    Future<LoginResponse> login(
    LoginRequest request,
  ) async {
    final response = await _authService.login(request);

    await _storageService.saveAuthData(
      accessToken: response.accessToken,
      tokenType: response.tokenType,
      role: response.role.name,
      firstName: response.firstName,
      lastName: response.lastName,
    );

    return response;
  }

  Future<RegisterResponse> register(
    RegisterRequest request,
  ) async {
    return await _authService.register(request);
  }

  Future<String> forgotPassword(
    ForgotPasswordRequest request,
  ) async {
    return await _authService.forgotPassword(request);
  }

  Future<String> resetPassword(
    ResetPasswordRequest request,
  ) async {
    return await _authService.resetPassword(request);
  }

  Future<void> logout() async {
    await _storageService.clearAuthData();
  }
}