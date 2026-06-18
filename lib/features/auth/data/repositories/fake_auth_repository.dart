import 'dart:async';

import '../../../../core/fakes/demo_seed.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/auth_repository.dart';

/// In-memory [AuthRepository]. Signs in instantly as the demo user.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository();

  final _controller = StreamController<Profile?>.broadcast();
  Profile? _profile;

  @override
  Profile? get currentProfile => _profile;

  @override
  Stream<Profile?> watchProfile() async* {
    yield _profile;
    yield* _controller.stream;
  }

  @override
  Future<Profile> signInAnonymously() async {
    await Future<void>.delayed(DemoSeed.latency);
    _profile = const Profile(
      id: DemoSeed.currentUserId,
      displayName: DemoSeed.currentUserName,
    );
    _controller.add(_profile);
    return _profile!;
  }

  @override
  Future<Profile> setDisplayName(String displayName) async {
    await Future<void>.delayed(DemoSeed.latency);
    final current = _profile ??
        const Profile(id: DemoSeed.currentUserId, displayName: '');
    _profile = current.copyWith(displayName: displayName);
    _controller.add(_profile);
    return _profile!;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(DemoSeed.latency);
    _profile = null;
    _controller.add(null);
  }
}
