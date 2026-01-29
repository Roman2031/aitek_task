import 'package:peanut/services/api_client.dart';
import 'package:peanut/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login(String login, String password) async {
    final data = await ApiClient.postJson(
      'https://peanut.ifxdb.com/api/ClientCabinetBasic/IsAccountCredentialsCorrect',
      {'login': login, 'password': password},
    );
    return data as Map<String, dynamic>;
  }

  Future<void> persistCredentials(String login, String token) async {
    final auth = LocalStorage.getAuthBox();
    await auth.put('login', login);
    await auth.put('token', token);
    // Also write to SharedPreferences for backward compatibility
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('login', login);
    await prefs.setString('token', token);
  }

  Future<void> clear() async {
    final auth = LocalStorage.getAuthBox();
    await auth.clear();
  }

  String? get token => LocalStorage.getAuthBox().get('token') as String?;
  String? get savedLogin => LocalStorage.getAuthBox().get('login') as String?;
}
