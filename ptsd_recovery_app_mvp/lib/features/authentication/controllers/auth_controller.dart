import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';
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

  Future<LoginResponse?> login(
    LoginRequest request,
  ) async {
    try {
      final response = await _authService.login(request);

      await _storageService.saveAuthData(
        accessToken: response.accessToken,
        tokenType: response.tokenType,
        role: response.role.name,
      );

      return response;
    } catch (e) {
      return null;
    }
  }

  Future<RegisterResponse> register(
    RegisterRequest request,
  ) async {
    return await _authService.register(request);
  }

  Future<void> logout() async {
    await _storageService.clearAuthData();
  }
}