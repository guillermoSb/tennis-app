import '../../../../core/fakes/demo_seed.dart';
import '../../domain/entities/match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../../domain/value_objects/match_status.dart';

/// In-memory [MatchesRepository] seeded so the pool view shows all three
/// states: confirmed (predictable), tbd, and finished.
class FakeMatchesRepository implements MatchesRepository {
  static final DateTime _now = DateTime.now();

  static final List<Match> _seed = [
    // Confirmed & future — predictable. Best of 5.
    Match(
      id: 'match-001',
      tournamentId: DemoSeed.tournamentId,
      round: 'Quarterfinal',
      player1Id: 1, // Alcaraz
      player2Id: 2, // Sinner
      bestOf: 5,
      startsAt: _now.add(const Duration(days: 2, hours: 3)),
      status: MatchStatus.confirmed,
    ),
    // Confirmed & future — best of 3.
    Match(
      id: 'match-002',
      tournamentId: DemoSeed.tournamentId,
      round: 'Quarterfinal',
      player1Id: 4, // Zverev
      player2Id: 7, // Ruud
      bestOf: 3,
      startsAt: _now.add(const Duration(days: 1, hours: 6)),
      status: MatchStatus.confirmed,
    ),
    // TBD — shown but not predictable.
    Match(
      id: 'match-003',
      tournamentId: DemoSeed.tournamentId,
      round: 'Semifinal',
      bestOf: 5,
      status: MatchStatus.tbd,
    ),
    // Finished — shows the real scoreline; drives scoring.
    Match(
      id: 'match-004',
      tournamentId: DemoSeed.tournamentId,
      round: 'Round of 16',
      player1Id: 3, // Djokovic
      player2Id: 8, // Rune
      bestOf: 5,
      startsAt: _now.subtract(const Duration(days: 1)),
      status: MatchStatus.finished,
      actualSets: [1, 2, 1, 1], // Djokovic 3–1
    ),
  ];

  @override
  Future<List<Match>> forTournament(String tournamentId) async {
    await Future<void>.delayed(DemoSeed.latency);
    final matches =
        _seed.where((m) => m.tournamentId == tournamentId).toList();
    matches.sort(_poolViewOrder);
    return matches;
  }

  @override
  Future<Match?> getById(String matchId) async {
    await Future<void>.delayed(DemoSeed.latency);
    for (final m in _seed) {
      if (m.id == matchId) return m;
    }
    return null;
  }

  /// Confirmed-soonest first, then TBD, then finished.
  static int _poolViewOrder(Match a, Match b) {
    int rank(Match m) => switch (m.status) {
          MatchStatus.confirmed => 0,
          MatchStatus.started => 1,
          MatchStatus.tbd => 2,
          MatchStatus.finished => 3
        };
    final byStatus = rank(a).compareTo(rank(b));
    if (byStatus != 0) return byStatus;
    final aAt = a.startsAt;
    final bAt = b.startsAt;
    if (aAt == null && bAt == null) return 0;
    if (aAt == null) return 1;
    if (bAt == null) return -1;
    return aAt.compareTo(bAt);
  }
}
