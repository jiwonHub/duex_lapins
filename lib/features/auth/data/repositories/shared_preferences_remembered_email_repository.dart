import 'package:deux_lapins/features/auth/domain/repositories/remembered_email_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesRememberedEmailRepository
    implements RememberedEmailRepository {
  SharedPreferencesRememberedEmailRepository(this._prefs);

  static const _key = 'deux_lapins.remembered_email';

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> load() async {
    final email = await _prefs.getString(_key);

    if (email == null || email.trim().isEmpty) {
      return null;
    }

    return email.trim();
  }

  @override
  Future<void> save(String email) {
    return _prefs.setString(_key, email.trim());
  }

  @override
  Future<void> clear() {
    return _prefs.remove(_key);
  }
}