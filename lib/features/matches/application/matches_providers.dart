import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/fake_matches_repository.dart';
import '../domain/entities/match.dart';
import '../domain/repositories/matches_repository.dart';

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  return FakeMatchesRepository();
});

/// Matches for a tournament, ordered for the pool view.
final matchesForTournamentProvider =
    FutureProvider.family<List<Match>, String>((ref, tournamentId) {
  return ref.watch(matchesRepositoryProvider).forTournament(tournamentId);
});

final matchProvider = FutureProvider.family<Match?, String>((ref, matchId) {
  return ref.watch(matchesRepositoryProvider).getById(matchId);
});
