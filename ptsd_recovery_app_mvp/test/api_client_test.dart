import 'package:flutter_test/flutter_test.dart';

import 'package:ptsd_recovery_app_mvp/core/network/api_client.dart';

void main() {
  test('ApiClient can be created', () {
    const client = ApiClient(
      baseUrl: 'http://10.0.2.2:8000',
    );

    expect(
      client.baseUrl,
      'http://10.0.2.2:8000',
    );
  });
}