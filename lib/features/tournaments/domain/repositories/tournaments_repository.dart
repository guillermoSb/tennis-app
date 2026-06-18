import '../entities/tournament.dart';

/// Read-only access to tournaments (seeded server-side).
abstract interface class TournamentsRepository {
  Future<List<Tournament>> getAll();

  Future<Tournament?> getById(String id);
}
