import 'package:flutter_test/flutter_test.dart';

import 'package:ptsd_recovery_app_mvp/core/network/api_client.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/login_request.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/login_response.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/user_role.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/services/auth_service.dart';

void main() {
  group('AuthService Login Tests', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService(
        apiClient: const ApiClient(
          baseUrl: 'http://127.0.0.1:8000',
        ),
      );
    });

    test('Login succeeds with valid credentials', () async {
      const request = LoginRequest(
        email: 'test@gmail.com',
        password: '123456',
      );

      final response = await authService.login(request);

      expect(response, isA<LoginResponse>());
      expect(response.accessToken, isNotEmpty);
      expect(response.tokenType.toLowerCase(), 'bearer');
      expect(response.role, UserRole.patient);
    });

    test('Login fails with invalid credentials', () async {
      const request = LoginRequest(
        email: 'invalid_test@gmail.com',
        password: 'wrongpassword',
      );

      expect(
        () => authService.login(request),
        throwsException,
      );
    });
  });
}