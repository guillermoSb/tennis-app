import 'dart:math';

import '../../../../core/fakes/demo_seed.dart';
import '../../domain/entities/pool.dart';
import '../../domain/entities/pool_member.dart';
import '../../domain/repositories/pools_repository.dart';

/// In-memory [PoolsRepository]. Attributes ownership/membership to the demo
/// user and seeds one ready-made pool.
class FakePoolsRepository implements PoolsRepository {
  FakePoolsRepository() {
    final now = DateTime.now();
    final seedPool = Pool(
      id: DemoSeed.poolId,
      tournamentId: DemoSeed.tournamentId,
      ownerId: DemoSeed.currentUserId,
      name: 'Friday Night Tennis',
      joinCode: DemoSeed.poolJoinCode,
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(days: 3)),
    );
    _pools[seedPool.id] = seedPool;
    _members[seedPool.id] = [
      PoolMember(
        poolId: seedPool.id,
        userId: DemoSeed.currentUserId,
        displayName: DemoSeed.currentUserName,
        joinedAt: now.subtract(const Duration(days: 3)),
      ),
      PoolMember(
        poolId: seedPool.id,
        userId: DemoSeed.friendUserId,
        displayName: DemoSeed.friendUserName,
        joinedAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  final Map<String, Pool> _pools = {};
  final Map<String, List<PoolMember>> _members = {};
  final Random _random = Random();

  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  @override
  Future<List<Pool>> myPools() async {
    await Future<void>.delayed(DemoSeed.latency);
    return _pools.values
        .where((p) => _members[p.id]
                ?.any((m) => m.userId == DemoSeed.currentUserId) ??
            false)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<Pool?> getById(String poolId) async {
    await Future<void>.delayed(DemoSeed.latency);
    return _pools[poolId];
  }

  @override
  Future<Pool?> getByJoinCode(String joinCode) async {
    await Future<void>.delayed(DemoSeed.latency);
    final code = joinCode.trim().toUpperCase();
    for (final pool in _pools.values) {
      if (pool.joinCode == code) return pool;
    }
    return null;
  }

  @override
  Future<Pool> createPool({
    required String tournamentId,
    required String name,
  }) async {
    await Future<void>.delayed(DemoSeed.latency);
    final now = DateTime.now();
    final pool = Pool(
      id: 'pool-${now.microsecondsSinceEpoch}',
      tournamentId: tournamentId,
      ownerId: DemoSeed.currentUserId,
      name: name.trim(),
      joinCode: _generateUniqueCode(),
      createdAt: now,
      updatedAt: now,
    );
    _pools[pool.id] = pool;
    _members[pool.id] = [
      PoolMember(
        poolId: pool.id,
        userId: DemoSeed.currentUserId,
        displayName: DemoSeed.currentUserName,
        joinedAt: now,
      ),
    ];
    return pool;
  }

  @override
  Future<Pool> joinByCode(String joinCode) async {
    await Future<void>.delayed(DemoSeed.latency);
    final pool = await getByJoinCode(joinCode);
    if (pool == null) {
      throw StateError('No pool found for code "$joinCode"');
    }
    final members = _members.putIfAbsent(pool.id, () => []);
    final already =
        members.any((m) => m.userId == DemoSeed.currentUserId);
    if (!already) {
      members.add(PoolMember(
        poolId: pool.id,
        userId: DemoSeed.currentUserId,
        displayName: DemoSeed.currentUserName,
        joinedAt: DateTime.now(),
      ));
    }
    return pool;
  }

  @override
  Future<List<PoolMember>> membersOf(String poolId) async {
    await Future<void>.delayed(DemoSeed.latency);
    return List.unmodifiable(_members[poolId] ?? const []);
  }

  String _generateUniqueCode() {
    String code;
    do {
      code = List.generate(
        6,
        (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
      ).join();
    } while (_pools.values.any((p) => p.joinCode == code));
    return code;
  }
}
