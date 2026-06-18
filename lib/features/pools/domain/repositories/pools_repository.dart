import '../entities/pool.dart';
import '../entities/pool_member.dart';

/// Pools + membership (create / join / read).
abstract interface class PoolsRepository {
  /// Pools the current user owns or has joined.
  Future<List<Pool>> myPools();

  Future<Pool?> getById(String poolId);

  /// Resolve a pool from a share code (the `/join/<code>` deep link).
  Future<Pool?> getByJoinCode(String joinCode);

  /// Create a pool for [tournamentId]; generates a unique [Pool.joinCode].
  Future<Pool> createPool({
    required String tournamentId,
    required String name,
  });

  /// Join a pool by code, inserting a membership for the current user.
  /// Returns the joined pool.
  Future<Pool> joinByCode(String joinCode);

  Future<List<PoolMember>> membersOf(String poolId);
}
