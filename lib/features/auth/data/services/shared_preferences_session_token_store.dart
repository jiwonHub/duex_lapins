import 'package:deux_lapins/core/network/session_token_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSessionTokenStore implements SessionTokenStore {
  SharedPreferencesSessionTokenStore(this._prefs);

  static const _key = 'deux_lapins.refresh_token';
  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> readRefreshToken() => _prefs.getString(_key);

  @override
  Future<void> saveRefreshToken(String token) =>
      _prefs.setString(_key, token);

  @override
  Future<void> deleteRefreshToken() => _prefs.remove(_key);
}