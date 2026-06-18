import '../../domain/entities/match.dart';
import '../../domain/value_objects/match_status.dart';

/// Maps the `matches` row to/from a [Match].
class MatchDto {
  const MatchDto({
    required this.id,
    required this.tournamentId,
    required this.bestOf,
    required this.status,
    this.round,
    this.player1Id,
    this.player2Id,
    this.startsAt,
    this.actualSets,
  });

  final String id;
  final String tournamentId;
  final String? round;
  final int? player1Id;
  final int? player2Id;
  final int bestOf;
  final String? startsAt;
  final String status;
  final List<int>? actualSets;

  factory MatchDto.fromJson(Map<String, dynamic> json) => MatchDto(
        id: json['id'] as String,
        tournamentId: json['tournament_id'] as String,
        round: json['round'] as String?,
        player1Id: json['player1_id'] as int?,
        player2Id: json['player2_id'] as int?,
        bestOf: json['best_of'] as int,
        startsAt: json['starts_at'] as String?,
        status: json['status'] as String,
        actualSets: (json['actual_sets'] as List?)?.cast<int>(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tournament_id': tournamentId,
        'round': round,
        'player1_id': player1Id,
        'player2_id': player2Id,
        'best_of': bestOf,
        'starts_at': startsAt,
        'status': status,
        'actual_sets': actualSets,
      };

  Match toEntity() => Match(
        id: id,
        tournamentId: tournamentId,
        round: round,
        player1Id: player1Id,
        player2Id: player2Id,
        bestOf: bestOf,
        startsAt: startsAt == null ? null : DateTime.parse(startsAt!),
        status: MatchStatus.fromValue(status),
        actualSets: actualSets,
      );
}
