abstract class RecentlyViewedRepository {
  Future<List<String>> load();

  Future<void> save(List<String> productIds);
}