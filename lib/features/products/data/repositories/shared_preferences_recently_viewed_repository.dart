import 'package:deux_lapins/features/products/domain/repositories/recently_viewed_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesRecentlyViewedRepository
    implements RecentlyViewedRepository {
  SharedPreferencesRecentlyViewedRepository(this._prefs);

  static const _key = 'deux_lapins.recently_viewed.v1';

  final SharedPreferencesAsync _prefs;

  @override
  Future<List<String>> load() async {
    final ids = await _prefs.getStringList(_key);

    return List<String>.unmodifiable(
      (ids ?? const <String>[])
          .where((id) => id.isNotEmpty)
          .toSet(),
    );
  }

  @override
  Future<void> save(List<String> productIds) async {
    if (productIds.isEmpty) {
      await _prefs.remove(_key);
      return;
    }

    await _prefs.setStringList(_key, productIds);
  }
}