import 'package:flutter/foundation.dart' show listEquals;

import '../../../matches/domain/value_objects/set_sequence.dart';

/// Pure scoring of a prediction against a real result (§9).
///
/// Tiers are **exclusive**: a perfect call is 3, not 1 + 3. Swap to additive or
/// add a scoreline tier here without touching anything else.
abstract final class Scoring {
  Scoring._();

  static const int exactPoints = 3;
  static const int winnerPoints = 1;
  static const int wrongPoints = 0;

  /// Points for one `(prediction, result)` pair, or `null` if the match isn't
  /// finished yet (no [actualSets]).
  static int? points({
    required List<int> predictedSets,
    required List<int>? actualSets,
    required int bestOf,
  }) {
    if (actualSets == null) return null;
    if (listEquals(predictedSets, actualSets)) return exactPoints;

    final predictedWinner = SetRules.decidedWinner(predictedSets, bestOf);
    final actualWinner = SetRules.decidedWinner(actualSets, bestOf);
    if (predictedWinner != null && predictedWinner == actualWinner) {
      return winnerPoints;
    }
    return wrongPoints;
  }
}
