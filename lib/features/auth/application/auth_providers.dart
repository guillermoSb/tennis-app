import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/fake_auth_repository.dart';
import '../domain/entities/profile.dart';
import '../domain/repositories/auth_repository.dart';

/// Swap this single line for the Supabase-backed repo later.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FakeAuthRepository();
});

/// The signed-in profile stream (null = signed out).
final authStateProvider = StreamProvider<Profile?>((ref) {
  return ref.watch(authRepositoryProvider).watchProfile();
});

/// Convenience: the current profile, or null while loading / signed out.
final currentProfileProvider = Provider<Profile?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

/// True once we have a profile *with* a display name (sign-in fully complete).
final isSignedInProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentProfileProvider);
  return profile != null && profile.hasDisplayName;
});
