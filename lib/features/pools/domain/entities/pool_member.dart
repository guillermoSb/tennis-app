import 'package:equatable/equatable.dart';

/// Membership of a user in a pool. Primary key is `(poolId, userId)`.
class PoolMember extends Equatable {
  const PoolMember({
    required this.poolId,
    required this.userId,
    required this.joinedAt,
    this.displayName,
  });

  final String poolId;
  final String userId;
  final DateTime joinedAt;

  /// Denormalised for convenience in member lists / leaderboards.
  final String? displayName;

  PoolMember copyWith({
    String? poolId,
    String? userId,
    DateTime? joinedAt,
    String? displayName,
  }) {
    return PoolMember(
      poolId: poolId ?? this.poolId,
      userId: userId ?? this.userId,
      joinedAt: joinedAt ?? this.joinedAt,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  List<Object?> get props => [poolId, userId, joinedAt, displayName];
}
