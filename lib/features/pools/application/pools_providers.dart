import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/fake_pools_repository.dart';
import '../domain/entities/pool.dart';
import '../domain/entities/pool_member.dart';
import '../domain/repositories/pools_repository.dart';

final poolsRepositoryProvider = Provider<PoolsRepository>((ref) {
  return FakePoolsRepository();
});

/// Pools the current user owns or has joined.
final myPoolsProvider = FutureProvider<List<Pool>>((ref) {
  return ref.watch(poolsRepositoryProvider).myPools();
});

final poolProvider = FutureProvider.family<Pool?, String>((ref, poolId) {
  return ref.watch(poolsRepositoryProvider).getById(poolId);
});

final poolMembersProvider =
    FutureProvider.family<List<PoolMember>, String>((ref, poolId) {
  return ref.watch(poolsRepositoryProvider).membersOf(poolId);
});
