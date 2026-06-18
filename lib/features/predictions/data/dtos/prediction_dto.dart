import '../../domain/entities/prediction.dart';

/// Maps the `predictions` row to/from a [Prediction].
class PredictionDto {
  const PredictionDto({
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
  final List<int> predictedSets;
  final int predictedWinnerSide;
  final String createdAt;
  final String updatedAt;

  factory PredictionDto.fromJson(Map<String, dynamic> json) => PredictionDto(
        id: json['id'] as String,
        poolId: json['pool_id'] as String,
        userId: json['user_id'] as String,
        matchId: json['match_id'] as String,
        predictedSets: (json['predicted_sets'] as List).cast<int>(),
        predictedWinnerSide: json['predicted_winner_side'] as int,
        createdAt: json['created_at'] as String,
        updatedAt: json['updated_at'] as String,
      );

  /// Write payload for an upsert. `id` and timestamps are server-managed.
  Map<String, dynamic> toUpsertJson() => {
        'pool_id': poolId,
        'user_id': userId,
        'match_id': matchId,
        'predicted_sets': predictedSets,
        'predicted_winner_side': predictedWinnerSide,
      };

  Prediction toEntity() => Prediction(
        id: id,
        poolId: poolId,
        userId: userId,
        matchId: matchId,
        predictedSets: predictedSets,
        predictedWinnerSide: predictedWinnerSide,
        createdAt: DateTime.parse(createdAt),
        updatedAt: DateTime.parse(updatedAt),
      );
}
