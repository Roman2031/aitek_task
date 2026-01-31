import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String? message;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

class ApiClient {
  static const Duration _defaultTimeout = Duration(seconds: 10);
  final http.Client _client;
  String baseUrl = '';

  ApiClient({http.Client? client})
    : _client = client ?? http.Client(),
      baseUrl = dotenv.env['BASE_URL'] ?? '';

  Future<dynamic> postJson(
    String endpoint,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) async {
    final url = '$baseUrl$endpoint';

    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(timeout ?? _defaultTimeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'HTTP ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
      dynamic decoded;
      decoded = endpoint == '/GetLastFourNumbersPhone'
          ? response.body
          : jsonDecode(response.body);
      return decoded;
    } on TimeoutException {
      throw ApiException('Request timed out');
    } on http.ClientException {
      throw ApiException('Network error');
    }
  }
}
