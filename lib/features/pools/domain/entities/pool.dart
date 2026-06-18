import 'package:equatable/equatable.dart';

/// A contest a user creates against a tournament. Friends join via [joinCode];
/// predictions and the leaderboard are scoped to the pool.
class Pool extends Equatable {
  const Pool({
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
  final DateTime createdAt;
  final DateTime updatedAt;

  Pool copyWith({
    String? id,
    String? tournamentId,
    String? ownerId,
    String? name,
    String? joinCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Pool(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      joinCode: joinCode ?? this.joinCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, tournamentId, ownerId, name, joinCode, createdAt, updatedAt];
}
