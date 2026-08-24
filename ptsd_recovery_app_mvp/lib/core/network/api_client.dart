import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl;

  const ApiClient({
    required this.baseUrl,
  });

  Map<String, String> _buildHeaders(String? token) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  dynamic _decodeBody(http.Response response) {
    return response.body.isNotEmpty
        ? jsonDecode(response.body)
        : {};
  }

  Exception _errorFor(
    http.Response response,
    dynamic decodedBody,
  ) {
    final message = decodedBody is Map<String, dynamic>
        ? decodedBody['detail']?.toString()
        : null;

    return Exception(
      message ?? 'Request failed with status ${response.statusCode}',
    );
  }

  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _buildHeaders(token),
      body: jsonEncode(body),
    );

    final decoded = _decodeBody(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decoded as Map<String, dynamic>;
    }

    throw _errorFor(response, decoded);
  }

  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: _buildHeaders(token),
      body: jsonEncode(body),
    );

    final decoded = _decodeBody(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decoded as Map<String, dynamic>;
    }

    throw _errorFor(response, decoded);
  }

  Future<Map<String, dynamic>> delete(
    String endpoint, {
    String? token,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: _buildHeaders(token),
    );

    final decoded = _decodeBody(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decoded as Map<String, dynamic>;
    }

    throw _errorFor(response, decoded);
  }

  Future<dynamic> get(
    String endpoint, {
    String? token,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _buildHeaders(token),
    );

    final decoded = _decodeBody(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decoded;
    }

    throw _errorFor(response, decoded);
  }
}