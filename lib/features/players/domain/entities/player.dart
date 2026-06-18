import 'package:equatable/equatable.dart';

/// A tennis player, imported from `tennisATPRanking.csv` (~500 rows).
///
/// `country` is the **full country name** ("Spain", "Czechia") as it comes in
/// the CSV — not an IOC/ISO code. Flag rendering maps the name separately.
class Player extends Equatable {
  const Player({
    required this.id,
    required this.name,
    required this.country,
    this.rank,
    this.points,
    this.tournamentsPlayed,
    this.bestRank,
  });

  final int id;
  final String name;
  final String country;
  final int? rank;
  final int? points;
  final int? tournamentsPlayed;
  final int? bestRank;

  Player copyWith({
    int? id,
    String? name,
    String? country,
    int? rank,
    int? points,
    int? tournamentsPlayed,
    int? bestRank,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      rank: rank ?? this.rank,
      points: points ?? this.points,
      tournamentsPlayed: tournamentsPlayed ?? this.tournamentsPlayed,
      bestRank: bestRank ?? this.bestRank,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, country, rank, points, tournamentsPlayed, bestRank];
}
