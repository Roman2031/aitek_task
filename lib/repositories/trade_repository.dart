import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:peanut/services/api_client.dart';
import 'package:hive/hive.dart';

class TradeRepository {
  final ApiClient apiClient;
  final Box? tradeBox;

  TradeRepository({required this.apiClient, this.tradeBox});

  Future<List<Map<String, dynamic>>> getOpenTrades(String login, String token) async {
    try {
      final endpoint = dotenv.env['GetOpenTrades'] ?? '';
      final body = {'login': login, 'token': token};
      print('login: $login, token: $token');
      
      final data = await apiClient.postJson(endpoint, body);
      
      if (data is List) {
        final trades = List<Map<String, dynamic>>.from(data);
        tradeBox?.put('trades_$login', trades);
        return trades;
      }

      throw ApiException('Unexpected trades response format');
    } catch (e) {
      if (tradeBox != null && tradeBox!.containsKey('trades_$login')) {
         final cached = tradeBox!.get('trades_$login');
         if (cached is List) {
            // Depending on how Hive stores List<Map>, we might need to cast
            // Hive often stores List<dynamic> or List<Object?>
            return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
         }
      }
      rethrow;
    }
  }
}
