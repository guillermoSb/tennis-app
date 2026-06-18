import '../../domain/entities/player.dart';

/// Maps the `players` row to/from a [Player].
class PlayerDto {
  const PlayerDto({
    required this.playerId,
    required this.name,
    required this.country,
    this.rank,
    this.points,
    this.tournamentsPlayed,
    this.bestRank,
  });

  final int playerId;
  final String name;
  final String country;
  final int? rank;
  final int? points;
  final int? tournamentsPlayed;
  final int? bestRank;

  factory PlayerDto.fromJson(Map<String, dynamic> json) => PlayerDto(
        playerId: json['player_id'] as int,
        name: json['name'] as String,
        country: json['country'] as String,
        rank: json['rank'] as int?,
        points: json['points'] as int?,
        tournamentsPlayed: json['tournaments_played'] as int?,
        bestRank: json['best_rank'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'player_id': playerId,
        'name': name,
        'country': country,
        'rank': rank,
        'points': points,
        'tournaments_played': tournamentsPlayed,
        'best_rank': bestRank,
      };

  Player toEntity() => Player(
        id: playerId,
        name: name,
        country: country,
        rank: rank,
        points: points,
        tournamentsPlayed: tournamentsPlayed,
        bestRank: bestRank,
      );
}
