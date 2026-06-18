import '../entities/profile.dart';

/// Auth + the one-time `display_name` capture.
abstract interface class AuthRepository {
  /// Emits the current [Profile], or `null` when signed out.
  Stream<Profile?> watchProfile();

  /// The current profile synchronously, if signed in.
  Profile? get currentProfile;

  /// Anonymous (one-tap) sign-in. Returns the freshly created profile, which
  /// may still need a [setDisplayName] call.
  Future<Profile> signInAnonymously();

  /// Sets the one-time display name on the current profile.
  Future<Profile> setDisplayName(String displayName);

  Future<void> signOut();
}
