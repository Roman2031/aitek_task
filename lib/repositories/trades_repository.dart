import 'package:peanut/services/api_client.dart';
import 'package:peanut/models/trade_model.dart';
import 'package:peanut/services/local_storage.dart';

class TradesRepository {
  Future<List<Trade>> fetchTrades(String login, String token) async {
    try {
      final raw = await ApiClient.getOpenTrades(login, token);
      final trades = raw.map((e) => Trade.fromJson(Map<String, dynamic>.from(e))).toList();
      // persist trades for offline use
      await LocalStorage.storeTradesForLogin(login, trades);
      return trades;
    } on ApiException {
      // try cached result
      final cached = LocalStorage.fetchTradesForLogin(login);
      if (cached != null && cached.isNotEmpty) {
        return cached.map((e) => e is Trade ? e : Trade.fromJson(Map<String, dynamic>.from(e))).toList();
      }
      rethrow;
    } catch (e) {
      final cached = LocalStorage.fetchTradesForLogin(login);
      if (cached != null && cached.isNotEmpty) {
        return cached.map((e) => e is Trade ? e : Trade.fromJson(Map<String, dynamic>.from(e))).toList();
      }
      throw ApiException('Unexpected trades data format');
    }
  }
}
