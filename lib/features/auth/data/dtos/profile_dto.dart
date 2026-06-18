import '../../domain/entities/profile.dart';

/// Maps the `profiles` row to/from a [Profile].
class ProfileDto {
  const ProfileDto({required this.id, required this.displayName});

  final String id;
  final String? displayName;

  factory ProfileDto.fromJson(Map<String, dynamic> json) => ProfileDto(
        id: json['id'] as String,
        displayName: json['display_name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'display_name': displayName,
      };

  Profile toEntity() => Profile(id: id, displayName: displayName ?? '');

  static ProfileDto fromEntity(Profile profile) =>
      ProfileDto(id: profile.id, displayName: profile.displayName);
}
