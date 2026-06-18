import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matches/application/matches_providers.dart';
import '../data/repositories/fake_players_repository.dart';
import '../domain/entities/player.dart';
import '../domain/repositories/players_repository.dart';

final playersRepositoryProvider = Provider<PlayersRepository>((ref) {
  return FakePlayersRepository();
});

/// Resolves a set of player ids to entities.
///
/// NOTE: the `Set<int>` family argument has *identity* equality, so only pass a
/// stable instance (e.g. a `const` set). Building a fresh set in a widget's
/// `build()` and passing it here makes the family key change every rebuild →
/// new provider → load → rebuild → infinite loop. For "players in these
/// matches", prefer [tournamentPlayersProvider], which is keyed by a stable id
/// and builds the set internally.
final playersByIdsProvider =
    FutureProvider.family<Map<int, Player>, Set<int>>((ref, ids) {
  return ref.watch(playersRepositoryProvider).getByIds(ids);
});

/// Every player appearing in a tournament's matches, resolved in one shot.
///
/// Keyed by [tournamentId] — a stable, value-equal `String` — so it doesn't
/// churn. The id set is derived *inside* the provider, never passed in from a
/// widget build.
final tournamentPlayersProvider =
    FutureProvider.family<Map<int, Player>, String>((ref, tournamentId) async {
  final matches =
      await ref.watch(matchesForTournamentProvider(tournamentId).future);
  final ids = <int>{
    for (final m in matches) ...[
      if (m.player1Id != null) m.player1Id!,
      if (m.player2Id != null) m.player2Id!,
    ],
  };
  if (ids.isEmpty) return const {};
  return ref.watch(playersRepositoryProvider).getByIds(ids);
});
