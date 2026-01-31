import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:peanut/models/acount_model.dart';
import 'package:peanut/services/api_client.dart';
import 'package:hive/hive.dart';

class ProfileRepository {
  final ApiClient apiClient;
  final Box? profileBox;

  ProfileRepository({required this.apiClient, this.profileBox});

  Future<AccountModel> getAccountInfo(String login, String token) async {
    try {
      final endpoint = dotenv.env['GetAccountInformation'] ?? '';
      // API expects int usually, but let's try-parse to be safe or send as is if parse fails.
      // Ideally check API docs. Assuming int is correct based on previous code, but keeping it safe.
      final loginInt = int.tryParse(login) ?? login; 
      final body = {'login': loginInt, 'token': token};
      
      final data = await apiClient.postJson(endpoint, body);
      
      if (data is Map) {
        // Handle Map<String, dynamic> or Map<dynamic, dynamic>
        final jsonMap = Map<String, dynamic>.from(data);
        final account = AccountModel.fromJson(jsonMap);
        // Cache
        profileBox?.put('account_$login', account);
        return account;
      }
      throw ApiException('Unexpected account info format: $data');
    } catch (e) {
      // Allow fallback to cache if network call fails
      if (profileBox != null && profileBox!.containsKey('account_$login')) {
        return profileBox!.get('account_$login') as AccountModel;
      }
      rethrow;
    }
  }

  Future<String> getLastFourNumbersPhone(String login, String token) async {
    try {
      final endpoint = dotenv.env['GetLastFourNumbersPhone'] ?? '';
      final body = {'login': login, 'token': token};
      
      final data = await apiClient.postJson(endpoint, body);
      final phone = data.toString();
      profileBox?.put('phone_$login', phone);
      return phone;
    } catch (e) {
      if (profileBox != null && profileBox!.containsKey('phone_$login')) {
        return profileBox!.get('phone_$login') as String;
      }
      rethrow;
    }
  }
}
