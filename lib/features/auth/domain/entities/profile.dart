import 'package:equatable/equatable.dart';

/// A signed-in user. Mirrors the `profiles` table (`id` = `auth.uid()`).
class Profile extends Equatable {
  const Profile({
    required this.id,
    required this.displayName,
  });

  final String id;
  final String displayName;

  bool get hasDisplayName => displayName.trim().isNotEmpty;

  Profile copyWith({
    String? id,
    String? displayName,
  }) {
    return Profile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  List<Object?> get props => [id, displayName];
}
