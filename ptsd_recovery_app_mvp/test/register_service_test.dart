import 'package:flutter_test/flutter_test.dart';

import 'package:ptsd_recovery_app_mvp/core/network/api_client.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/register_request.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/register_response.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/services/auth_service.dart';

void main() {
  group('AuthService Register Tests', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService(
        apiClient: const ApiClient(
          baseUrl: 'http://127.0.0.1:8000',
        ),
      );
    });

    test('Register with new email should succeed', () async {
      final email =
          'haris_test_${DateTime.now().millisecondsSinceEpoch}@gmail.com';

      final request = RegisterRequest(
        firstName: 'Haris',
        lastName: 'Khan',
        email: email,
        password: '123456',
      );

      final response = await authService.register(request);

      expect(response, isA<RegisterResponse>());
      expect(response.userId, isNotEmpty);
      expect(response.message, isNotEmpty);
    });

    test('Register with existing email should fail', () async {
      const request = RegisterRequest(
        firstName: 'Haris',
        lastName: 'Khan',
        email: 'existing@gmail.com',
        password: '123456',
      );

      expect(
        () => authService.register(request),
        throwsException,
      );
    });
  });
}