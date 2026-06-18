/// Route paths and names in one place. Keeps `context.goNamed(...)` calls
/// typo-proof and the path structure easy to see.
abstract final class Routes {
  Routes._();

  static const String signIn = '/signin';

  static const String pools = '/pools';
  static const String poolsName = 'pools';

  static const String createPool = '/pools/create';
  static const String createPoolName = 'createPool';

  /// `/pools/:poolId`
  static const String poolView = '/pools/:poolId';
  static const String poolViewName = 'poolView';

  /// `/pools/:poolId/matches/:matchId`
  static const String prediction = '/pools/:poolId/matches/:matchId';
  static const String predictionName = 'prediction';

  /// `/join/:code` — the share deep link.
  static const String join = '/join/:code';
  static const String joinName = 'join';

  static String poolViewPath(String poolId) => '/pools/$poolId';

  static String predictionPath(String poolId, String matchId) =>
      '/pools/$poolId/matches/$matchId';

  static String joinPath(String code) => '/join/$code';
}
