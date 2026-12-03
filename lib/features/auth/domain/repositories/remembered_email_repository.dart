abstract class RememberedEmailRepository {
  Future<String?> load();

  Future<void> save(String email);

  Future<void> clear();
}