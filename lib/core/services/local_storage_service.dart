import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static const String _keyToken = 'auth_token';
  static const String _keyNickname = 'user_nickname';

  Future<void> saveSession({required String token, String? nickname}) async {
    await _prefs.setString(_keyToken, token);
    if (nickname != null) {
      await _prefs.setString(_keyNickname, nickname);
    }
  }

  String? getToken() => _prefs.getString(_keyToken);
  String? getNickname() => _prefs.getString(_keyNickname);

  Future<void> clearSession() async {
    await _prefs.remove(_keyToken);
    await _prefs.remove(_keyNickname);
  }

  static const String _keyMonthlyLimit = 'monthly_limit';

  double getMonthlyLimit() => _prefs.getDouble(_keyMonthlyLimit) ?? 0.0;

  Future<void> updateMonthlyLimit(double limit) async {
    await _prefs.setDouble(_keyMonthlyLimit, limit);
  }

  bool hasSession() => getToken() != null;
}
