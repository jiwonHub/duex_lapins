import 'package:deux_lapins/features/products/domain/repositories/search_history_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSearchHistoryRepository
    implements SearchHistoryRepository {
  SharedPreferencesSearchHistoryRepository(this._prefs);

  static const _key = 'deux_lapins.search_history.v1';

  final SharedPreferencesAsync _prefs;

  @override
  Future<List<String>> load() async {
    final keywords = await _prefs.getStringList(_key);

    return List<String>.unmodifiable(
      (keywords ?? const <String>[])
          .map((keyword) => keyword.trim())
          .where((keyword) => keyword.isNotEmpty),
    );
  }

  @override
  Future<void> save(List<String> keywords) async {
    if (keywords.isEmpty) {
      await _prefs.remove(_key);
      return;
    }

    await _prefs.setStringList(_key, keywords);
  }
}