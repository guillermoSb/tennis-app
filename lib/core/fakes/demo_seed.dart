/// Shared identifiers used by the in-memory fake repositories so they
/// cross-reference consistently (a pool points at a real seeded tournament,
/// matches belong to it, etc). Delete this file once real repos land.
abstract final class DemoSeed {
  DemoSeed._();

  /// The "current user" the fakes attribute everything to before real auth.
  static const String currentUserId = 'user-demo-001';
  static const String currentUserName = 'You';

  /// A second member so pool lists / leaderboards aren't lonely.
  static const String friendUserId = 'user-demo-002';
  static const String friendUserName = 'Marta';

  static const String tournamentId = 'tour-usopen-2026';

  static const String poolId = 'pool-friends-001';
  static const String poolJoinCode = 'ACE123';

  /// Simulated network latency for the fakes.
  static const Duration latency = Duration(milliseconds: 280);
}
