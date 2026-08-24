import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const String _accessTokenKey = 'access_token';
  static const String _tokenTypeKey = 'token_type';
  static const String _roleKey = 'user_role';
  static const String _firstNameKey = 'first_name';
  static const String _lastNameKey = 'last_name';

  final FlutterSecureStorage _storage;

  const SecureStorageService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  Future<void> saveAuthData({
    required String accessToken,
    required String tokenType,
    required String role,
    required String firstName,
    required String lastName,
  }) async {
    await _storage.write(
      key: _accessTokenKey,
      value: accessToken,
    );

    await _storage.write(
      key: _tokenTypeKey,
      value: tokenType,
    );

    await _storage.write(
      key: _roleKey,
      value: role,
    );

    await _storage.write(
      key: _firstNameKey,
      value: firstName,
    );

    await _storage.write(
      key: _lastNameKey,
      value: lastName,
    );
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: _accessTokenKey);
  }

  Future<String?> getTokenType() async {
    return _storage.read(key: _tokenTypeKey);
  }

  Future<String?> getRole() async {
    return _storage.read(key: _roleKey);
  }

  Future<String?> getFirstName() async {
    return _storage.read(key: _firstNameKey);
  }

  Future<String?> getLastName() async {
    return _storage.read(key: _lastNameKey);
  }

  Future<void> clearAuthData() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _tokenTypeKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _firstNameKey);
    await _storage.delete(key: _lastNameKey);
  }

  Future<bool> hasValidSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}