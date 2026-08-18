import 'package:flutter_test/flutter_test.dart';

import 'package:ptsd_recovery_app_mvp/core/network/api_client.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/controllers/auth_controller.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/register_request.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/models/register_response.dart';
import 'package:ptsd_recovery_app_mvp/features/authentication/services/auth_service.dart';

void main() {
  group('AuthController Register Tests', () {
    late AuthController controller;

    setUp(() {
      final authService = AuthService(
        apiClient: const ApiClient(
          baseUrl: 'http://127.0.0.1:8000',
        ),
      );

      controller = AuthController(authService);
    });

    test('Register through controller should succeed', () async {
      final email =
          'controller_test_${DateTime.now().millisecondsSinceEpoch}@gmail.com';

      final request = RegisterRequest(
        firstName: 'Haris',
        lastName: 'Khan',
        email: email,
        password: '123456',
      );

      final response = await controller.register(request);

      expect(response, isA<RegisterResponse>());
      expect(response, isNotNull);
      expect(response.userId, isNotEmpty);
      expect(response.message, isNotEmpty);
    });

    test('Register through controller should reject existing email', () async {
      const request = RegisterRequest(
        firstName: 'Haris',
        lastName: 'Khan',
        email: 'existing@gmail.com',
        password: '123456',
      );

      final response = await controller.register(request);

      expect(response, isNull);
    });
  });
}