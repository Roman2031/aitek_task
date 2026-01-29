import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:peanut/services/env.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}

class ApiClient {
  static Duration get _defaultTimeout => Env.timeout();

  static Future<dynamic> postJson(String url, Map<String, dynamic> body,
      {Duration? timeout}) async {
    try {
      final response = await http
          .post(Uri.parse(url), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
          .timeout(timeout ?? _defaultTimeout);

      if (response.statusCode != 200) {
        throw ApiException('HTTP ${response.statusCode}', statusCode: response.statusCode);
      }
      
      final decoded = jsonDecode(response.body);
      return decoded;
    } on TimeoutException {
      throw ApiException('Request timed out');
    } on http.ClientException {
      throw ApiException('Network error');
    }
  }
  

  static Future<List<Map<String, dynamic>>> getOpenTrades(String login, String token) async {
    final url = '${Env.apiBaseUrl()}/api/ClientCabinetBasic/GetOpenTrades';
    final body = {'login': login, 'token': token};
    final data = await postJson(url, body);

    if (data is Map && data['trades'] is List) {
      return List<Map<String, dynamic>>.from(data['trades']);
    }
    if (data is List) {
      return List<Map<String, dynamic>>.from(data);
    }

    throw ApiException('Unexpected trades response format');
  }

  static Future<Map<String, dynamic>> getAccountInformation(int login, String token) async {
    final url = '${Env.apiBaseUrl()}/api/ClientCabinetBasic/GetAccountInformation';
    final body = {'login': login, 'token': token};
    final data = await postJson(url, body);
    if (data is Map<String, dynamic>) return data;
    throw ApiException('Unexpected account information format');
  }

  static Future<Map<String, dynamic>> getLastFourNumbersPhone(String login, String token) async {
    final url = '${Env.apiBaseUrl()}/api/ClientCabinetBasic/GetLastFourNumbersPhone';
    final body = {'login': login, 'token': token};
    final data = await postJson(url, body);
    if (data is Map<String, dynamic>) return data;
    throw ApiException('Unexpected phone response format');
  }
}
