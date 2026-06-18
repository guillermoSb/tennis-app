import '../entities/match.dart';

/// Read-only access to matches (seeded / managed server-side).
abstract interface class MatchesRepository {
  /// All matches for a tournament, ordered for the pool view (confirmed-soonest
  /// first, then tbd, then finished — implementation's choice).
  Future<List<Match>> forTournament(String tournamentId);

  Future<Match?> getById(String matchId);
}
