import 'package:peanut/services/api_client.dart';
import 'package:hive/hive.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthRepository {
  final ApiClient apiClient;
  final Box? authBox;
  
  AuthRepository({required this.apiClient, this.authBox});

  Future<Map<String, dynamic>> login(String login, String password) async {
    String endpoint = dotenv.env['IsAccountCredentialsCorrect'] ?? '';
    final data = await apiClient.postJson(
      endpoint,
      {'login': login, 'password': password},
    );

    if (data is Map && data['result'] == true && data['token'] != null) {
      await _persistToken(data['token'].toString(), login);
      return Map<String, dynamic>.from(data);
    } else {
      throw ApiException('Invalid credentials');
    }
  }

  Future<void> _persistToken(String token, String login) async {
    if (authBox != null) {
      await authBox!.put('token', token);
      await authBox!.put('login', login);
    }
  }

  Future<void> logout() async {
    if (authBox != null) {
      await authBox!.clear();
    }
  }

  Future<Map<String, String?>> getPersistentToken() async {
     String? token;
     String? login;

     if (authBox != null) {
       token = authBox!.get('token');
       login = authBox!.get('login');
     }

     // Fallback to .env
     if (token == null || token.isEmpty) {
       token = dotenv.env['TOKEN'];
       login = dotenv.env['LOGIN'];
     }

     return {
       'token': token,
       'login': login
     };
  }
}
