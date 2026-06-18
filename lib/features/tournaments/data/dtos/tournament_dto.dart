import '../../domain/entities/tournament.dart';

/// Maps the `tournaments` row to/from a [Tournament].
class TournamentDto {
  const TournamentDto({
    required this.id,
    required this.name,
    this.surface,
    this.startsAt,
  });

  final String id;
  final String name;
  final String? surface;
  final String? startsAt;

  factory TournamentDto.fromJson(Map<String, dynamic> json) => TournamentDto(
        id: json['id'] as String,
        name: json['name'] as String,
        surface: json['surface'] as String?,
        startsAt: json['starts_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'surface': surface,
        'starts_at': startsAt,
      };

  Tournament toEntity() => Tournament(
        id: id,
        name: name,
        surface: surface,
        startsAt: startsAt == null ? null : DateTime.parse(startsAt!),
      );
}
