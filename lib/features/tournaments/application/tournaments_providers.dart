import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/fake_tournaments_repository.dart';
import '../domain/entities/tournament.dart';
import '../domain/repositories/tournaments_repository.dart';

final tournamentsRepositoryProvider = Provider<TournamentsRepository>((ref) {
  return FakeTournamentsRepository();
});

/// All tournaments (for the create-pool picker).
final tournamentsProvider = FutureProvider<List<Tournament>>((ref) {
  return ref.watch(tournamentsRepositoryProvider).getAll();
});

final tournamentProvider =
    FutureProvider.family<Tournament?, String>((ref, id) {
  return ref.watch(tournamentsRepositoryProvider).getById(id);
});
