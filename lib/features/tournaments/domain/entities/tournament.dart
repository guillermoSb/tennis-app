import 'package:equatable/equatable.dart';

/// A first-class event (e.g. "US Open 2026"). Pools are created against one.
class Tournament extends Equatable {
  const Tournament({
    required this.id,
    required this.name,
    this.surface,
    this.startsAt,
  });

  final String id;
  final String name;
  final String? surface;
  final DateTime? startsAt;

  Tournament copyWith({
    String? id,
    String? name,
    String? surface,
    DateTime? startsAt,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      surface: surface ?? this.surface,
      startsAt: startsAt ?? this.startsAt,
    );
  }

  @override
  List<Object?> get props => [id, name, surface, startsAt];
}
