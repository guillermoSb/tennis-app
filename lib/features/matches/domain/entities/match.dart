import 'package:equatable/equatable.dart';

import '../value_objects/match_status.dart';
import '../value_objects/set_sequence.dart';

/// A match slot within a tournament. Starts life as [MatchStatus.tbd] with no
/// players, becomes [MatchStatus.confirmed] when both players and a start time
/// are set, and [MatchStatus.finished] once [actualSets] is filled in.
class Match extends Equatable {
  const Match({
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

  /// 3 or 5.
  final int bestOf;
  final DateTime? startsAt;
  final MatchStatus status;

  /// Side-encoded real result, e.g. `[1,2,1,1]`. Null until finished.
  final List<int>? actualSets;

  int get setsToWin => SetRules.setsToWin(bestOf);

  bool get hasStarted =>
      startsAt != null && !startsAt!.isAfter(DateTime.now());

  /// The lock: a [confirmed] match whose start time is still in the future can
  /// accept new or edited predictions. Pool membership is checked separately.
  bool isPredictable({DateTime? now}) {
    if (status != MatchStatus.confirmed) return false;
    if (startsAt == null) return false;
    return startsAt!.isAfter(now ?? DateTime.now());
  }

  /// The real winning side, derived from [actualSets]. Null unless finished.
  MatchSide? get actualWinner =>
      actualSets == null ? null : SetRules.decidedWinner(actualSets!, bestOf);

  Match copyWith({
    String? id,
    String? tournamentId,
    String? round,
    int? player1Id,
    int? player2Id,
    int? bestOf,
    DateTime? startsAt,
    MatchStatus? status,
    List<int>? actualSets,
  }) {
    return Match(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      round: round ?? this.round,
      player1Id: player1Id ?? this.player1Id,
      player2Id: player2Id ?? this.player2Id,
      bestOf: bestOf ?? this.bestOf,
      startsAt: startsAt ?? this.startsAt,
      status: status ?? this.status,
      actualSets: actualSets ?? this.actualSets,
    );
  }

  @override
  List<Object?> get props => [
        id,
        tournamentId,
        round,
        player1Id,
        player2Id,
        bestOf,
        startsAt,
        status,
        actualSets,
      ];
}
