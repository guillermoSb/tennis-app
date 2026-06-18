import '../../../../core/fakes/demo_seed.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/players_repository.dart';

/// In-memory [PlayersRepository] seeded with a handful of well-known ATP names.
/// Real data comes from the `tennisATPRanking.csv` import later.
class FakePlayersRepository implements PlayersRepository {
  static const List<Player> _seed = [
    Player(id: 1, name: 'Carlos Alcaraz', country: 'Spain', rank: 1, points: 9850),
    Player(id: 2, name: 'Jannik Sinner', country: 'Italy', rank: 2, points: 9100),
    Player(id: 3, name: 'Novak Djokovic', country: 'Serbia', rank: 3, points: 7200),
    Player(id: 4, name: 'Alexander Zverev', country: 'Germany', rank: 4, points: 6400),
    Player(id: 5, name: 'Daniil Medvedev', country: 'Russia', rank: 5, points: 5300),
    Player(id: 6, name: 'Taylor Fritz', country: 'United States', rank: 6, points: 4900),
    Player(id: 7, name: 'Casper Ruud', country: 'Norway', rank: 7, points: 4200),
    Player(id: 8, name: 'Holger Rune', country: 'Denmark', rank: 8, points: 3800),
  ];

  static final Map<int, Player> _byId = {for (final p in _seed) p.id: p};

  @override
  Future<Player?> getById(int id) async {
    await Future<void>.delayed(DemoSeed.latency);
    return _byId[id];
  }

  @override
  Future<Map<int, Player>> getByIds(Iterable<int> ids) async {
    await Future<void>.delayed(DemoSeed.latency);
    return {
      for (final id in ids)
        if (_byId[id] != null) id: _byId[id]!,
    };
  }

  @override
  Future<List<Player>> search(String query, {int limit = 30}) async {
    await Future<void>.delayed(DemoSeed.latency);
    final q = query.trim().toLowerCase();
    final matches = q.isEmpty
        ? _seed
        : _seed.where((p) => p.name.toLowerCase().contains(q)).toList();
    return matches.take(limit).toList();
  }
}
