import 'package:equatable/equatable.dart';

import '../../../matches/domain/value_objects/set_sequence.dart';

/// A user's per-set pick for a match, scoped to a pool. Unique per
/// `(poolId, userId, matchId)` — re-saving is an upsert, never a duplicate.
class Prediction extends Equatable {
  const Prediction({
    required this.id,
    required this.poolId,
    required this.userId,
    required this.matchId,
    required this.predictedSets,
    required this.predictedWinnerSide,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String poolId;
  final String userId;
  final String matchId;

  /// Side-encoded pick, e.g. `[1,2,1,1]`.
  final List<int> predictedSets;

  /// Derived from [predictedSets] on save; stored for cheap scoring/reads.
  final int predictedWinnerSide;

  final DateTime createdAt;
  final DateTime updatedAt;

  MatchSide get winnerSide => MatchSide.fromValue(predictedWinnerSide);

  Prediction copyWith({
    String? id,
    String? poolId,
    String? userId,
    String? matchId,
    List<int>? predictedSets,
    int? predictedWinnerSide,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Prediction(
      id: id ?? this.id,
      poolId: poolId ?? this.poolId,
      userId: userId ?? this.userId,
      matchId: matchId ?? this.matchId,
      predictedSets: predictedSets ?? this.predictedSets,
      predictedWinnerSide: predictedWinnerSide ?? this.predictedWinnerSide,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        poolId,
        userId,
        matchId,
        predictedSets,
        predictedWinnerSide,
        createdAt,
        updatedAt,
      ];
}
