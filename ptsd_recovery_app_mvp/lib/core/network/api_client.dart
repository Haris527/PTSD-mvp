import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl;

  const ApiClient({
    required this.baseUrl,
  });

  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    final responseBody = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : {};

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseBody as Map<String, dynamic>;
    }

    final message = responseBody is Map<String, dynamic>
        ? responseBody['detail']?.toString()
        : null;

    throw Exception(
      message ?? 'Request failed with status ${response.statusCode}',
    );
  }
}