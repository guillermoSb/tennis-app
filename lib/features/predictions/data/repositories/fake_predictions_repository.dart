import '../../../../core/fakes/demo_seed.dart';
import '../../domain/entities/prediction.dart';
import '../../domain/repositories/predictions_repository.dart';

/// In-memory [PredictionsRepository]. Upsert keyed by `(pool, user, match)`,
/// mirroring the unique constraint; no delete.
class FakePredictionsRepository implements PredictionsRepository {
  /// Keyed by the natural composite key so a re-save edits rather than dupes.
  final Map<String, Prediction> _byKey = {};

  String _key(String poolId, String userId, String matchId) =>
      '$poolId|$userId|$matchId';

  @override
  Future<Prediction?> myPrediction({
    required String poolId,
    required String matchId,
  }) async {
    await Future<void>.delayed(DemoSeed.latency);
    return _byKey[_key(poolId, DemoSeed.currentUserId, matchId)];
  }

  @override
  Future<List<Prediction>> myPredictionsForPool(String poolId) async {
    await Future<void>.delayed(DemoSeed.latency);
    return _byKey.values
        .where((p) =>
            p.poolId == poolId && p.userId == DemoSeed.currentUserId)
        .toList();
  }

  @override
  Future<Prediction> upsert({
    required String poolId,
    required String matchId,
    required List<int> predictedSets,
  }) async {
    await Future<void>.delayed(DemoSeed.latency);
    final key = _key(poolId, DemoSeed.currentUserId, matchId);
    final now = DateTime.now();
    // In a valid complete sequence the deciding (last) set is won by the match
    // winner, so the final entry is the winning side — no `best_of` needed.
    final winnerSide = predictedSets.last;
    final existing = _byKey[key];

    final prediction = Prediction(
      id: existing?.id ?? 'pred-${now.microsecondsSinceEpoch}',
      poolId: poolId,
      userId: DemoSeed.currentUserId,
      matchId: matchId,
      predictedSets: List.unmodifiable(predictedSets),
      predictedWinnerSide: winnerSide,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    _byKey[key] = prediction;
    return prediction;
  }

  @override
  Future<List<Prediction>> poolPredictionsForFinishedMatches(
    String poolId,
  ) async {
    await Future<void>.delayed(DemoSeed.latency);
    // The fake has no view of match status; the real repo filters by joining
    // `matches.status = 'finished'`. Here we just return all pool picks.
    return _byKey.values.where((p) => p.poolId == poolId).toList();
  }
}
