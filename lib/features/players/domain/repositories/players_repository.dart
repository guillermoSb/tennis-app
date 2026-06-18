import '../entities/player.dart';

/// Read-only access to the imported players table.
abstract interface class PlayersRepository {
  Future<Player?> getById(int id);

  /// Batch lookup, e.g. resolving both sides of a list of matches at once.
  Future<Map<int, Player>> getByIds(Iterable<int> ids);

  /// Name search for the picker / admin seeding.
  Future<List<Player>> search(String query, {int limit = 30});
}
