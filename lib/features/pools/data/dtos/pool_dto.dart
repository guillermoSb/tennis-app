import '../../domain/entities/pool.dart';

/// Maps the `pools` row to/from a [Pool].
class PoolDto {
  const PoolDto({
    required this.id,
    required this.tournamentId,
    required this.ownerId,
    required this.name,
    required this.joinCode,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String tournamentId;
  final String ownerId;
  final String name;
  final String joinCode;
  final String createdAt;
  final String updatedAt;

  factory PoolDto.fromJson(Map<String, dynamic> json) => PoolDto(
        id: json['id'] as String,
        tournamentId: json['tournament_id'] as String,
        ownerId: json['owner_id'] as String,
        name: json['name'] as String,
        joinCode: json['join_code'] as String,
        createdAt: json['created_at'] as String,
        updatedAt: json['updated_at'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tournament_id': tournamentId,
        'owner_id': ownerId,
        'name': name,
        'join_code': joinCode,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  Pool toEntity() => Pool(
        id: id,
        tournamentId: tournamentId,
        ownerId: ownerId,
        name: name,
        joinCode: joinCode,
        createdAt: DateTime.parse(createdAt),
        updatedAt: DateTime.parse(updatedAt),
      );
}
