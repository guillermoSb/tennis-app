import '../../../../core/fakes/demo_seed.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/repositories/tournaments_repository.dart';

/// In-memory [TournamentsRepository].
class FakeTournamentsRepository implements TournamentsRepository {
  static final List<Tournament> _seed = [
    Tournament(
      id: DemoSeed.tournamentId,
      name: 'US Open 2026',
      surface: 'Hard',
      startsAt: DateTime(2026, 8, 31),
    ),
    Tournament(
      id: 'tour-rolandgarros-2026',
      name: 'Roland-Garros 2026',
      surface: 'Clay',
      startsAt: DateTime(2026, 5, 24),
    ),
    Tournament(
      id: 'tour-wimbledon-2026',
      name: 'Wimbledon 2026',
      surface: 'Grass',
      startsAt: DateTime(2026, 6, 29),
    ),
  ];

  @override
  Future<List<Tournament>> getAll() async {
    await Future<void>.delayed(DemoSeed.latency);
    return List.unmodifiable(_seed);
  }

  @override
  Future<Tournament?> getById(String id) async {
    await Future<void>.delayed(DemoSeed.latency);
    for (final t in _seed) {
      if (t.id == id) return t;
    }
    return null;
  }
}
