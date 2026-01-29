import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:peanut/models/promo_adapter.dart';
import 'package:peanut/models/trade_model.dart';
import 'package:peanut/models/account_adapter.dart';

class LocalStorage {
  static const String authBox = 'auth';
  static const String tradesBox = 'trades';
  static const String promosBox = 'promos';
  static const String accountBox = 'account';

  static Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters
    Hive.registerAdapter(PromoAdapter());
    Hive.registerAdapter(TradeAdapter());
    Hive.registerAdapter(AccountModelAdapter());

    await Hive.openBox(authBox);
    await Hive.openBox(tradesBox);
    await Hive.openBox(promosBox);
    await Hive.openBox(accountBox);
  }

  /// Migrate token/login from SharedPreferences to Hive auth box. Non-destructive.
  static Future<void> migratePrefsToHive() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final login = prefs.getString('login');
    final auth = Hive.box(authBox);

    if (token != null && auth.get('token') == null) {
      auth.put('token', token);
    }
    if (login != null && auth.get('login') == null) {
      auth.put('login', login);
    }
  }

  /// Convenience getters
  static Box getAuthBox() => Hive.box(authBox);

  static Box getPromosBox() => Hive.box(promosBox);
  static Box getTradesBox() => Hive.box(tradesBox);
  static Box getAccountBox() => Hive.box(accountBox);

  /// Promos caching
  static Future<void> storePromos(List<dynamic> promos) async {
    final box = getPromosBox();
    await box.put('promos', promos);
    await box.put('promos_updated_at', DateTime.now().toIso8601String());
  }

  static List<dynamic>? fetchPromos() {
    final box = getPromosBox();
    final raw = box.get('promos');
    if (raw is List<dynamic>) return raw.cast<dynamic>();
    return null;
  }

  /// Trades caching per login
  static Future<void> storeTradesForLogin(String login, List<dynamic> trades) async {
    final box = getTradesBox();
    await box.put('trades_$login', trades);
    await box.put('trades_${login}_updated_at', DateTime.now().toIso8601String());
  }

  static List<dynamic>? fetchTradesForLogin(String login) {
    final box = getTradesBox();
    final raw = box.get('trades_$login');
    if (raw is List<dynamic>) return raw.cast<dynamic>();
    return null;
  }

  /// Account caching per login
  static Future<void> storeAccountForLogin(String login, dynamic account) async {
    final box = getAccountBox();
    await box.put('account_$login', account);
    await box.put('account_${login}_updated_at', DateTime.now().toIso8601String());
  }

  static dynamic fetchAccountForLogin(String login) {
    final box = getAccountBox();
    return box.get('account_$login');
  }
}
