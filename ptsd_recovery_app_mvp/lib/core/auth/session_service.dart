import '../storage/secure_storage_service.dart';

class SessionService {
  final SecureStorageService _storageService;

  const SessionService({
    SecureStorageService storageService = const SecureStorageService(),
  }) : _storageService = storageService;

  Future<bool> isLoggedIn() async {
    return _storageService.hasValidSession();
  }

  Future<String?> getRole() async {
    return _storageService.getRole();
  }

  Future<String?> getAccessToken() async {
    return _storageService.getAccessToken();
  }

  Future<void> logout() async {
    await _storageService.clearAuthData();
  }
}