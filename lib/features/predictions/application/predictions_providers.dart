import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/fake_predictions_repository.dart';
import '../domain/entities/prediction.dart';
import '../domain/repositories/predictions_repository.dart';

final predictionsRepositoryProvider = Provider<PredictionsRepository>((ref) {
  return FakePredictionsRepository();
});

/// All of the current user's picks in a pool, keyed by `matchId` for cheap
/// "have I predicted this?" lookups in the pool view.
final myPredictionsForPoolProvider =
    FutureProvider.family<Map<String, Prediction>, String>((ref, poolId) async {
  final list =
      await ref.watch(predictionsRepositoryProvider).myPredictionsForPool(poolId);
  return {for (final p in list) p.matchId: p};
});

/// Identifies a single prediction slot.
typedef PredictionRef = ({String poolId, String matchId});

/// The current user's pick for one match in one pool (null if none yet).
final myPredictionProvider =
    FutureProvider.family<Prediction?, PredictionRef>((ref, slot) {
  return ref.watch(predictionsRepositoryProvider).myPrediction(
        poolId: slot.poolId,
        matchId: slot.matchId,
      );
});
