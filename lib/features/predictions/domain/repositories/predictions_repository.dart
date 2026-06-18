import '../entities/prediction.dart';

/// Predictions, scoped to a pool. Saving is an upsert on
/// `(poolId, userId, matchId)`; there is no delete.
abstract interface class PredictionsRepository {
  /// The current user's pick for a match in a pool, if any.
  Future<Prediction?> myPrediction({
    required String poolId,
    required String matchId,
  });

  /// All of the current user's picks in a pool (badging the pool view).
  Future<List<Prediction>> myPredictionsForPool(String poolId);

  /// Create or update the current user's pick. [predictedSets] is assumed valid
  /// (validated by construction in the picker); the winner side is derived.
  Future<Prediction> upsert({
    required String poolId,
    required String matchId,
    required List<int> predictedSets,
  });

  /// Phase 2 leaderboard: every member's picks in a pool, for finished matches
  /// only (picks stay hidden pre-match).
  Future<List<Prediction>> poolPredictionsForFinishedMatches(String poolId);
}
