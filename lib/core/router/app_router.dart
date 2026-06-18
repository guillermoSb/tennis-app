import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/pools/presentation/screens/create_pool_screen.dart';
import '../../features/pools/presentation/screens/join_pool_screen.dart';
import '../../features/pools/presentation/screens/pool_view_screen.dart';
import '../../features/pools/presentation/screens/pools_home_screen.dart';
import '../../features/predictions/presentation/screens/prediction_screen.dart';
import 'routes.dart';

/// The app's [GoRouter], exposed as a provider so the redirect can read auth
/// state and so it rebuilds when the user signs in/out.
final goRouterProvider = Provider<GoRouter>((ref) {
  // Bridge the auth provider to a Listenable GoRouter can refresh on.
  final refresh = ValueNotifier<bool>(ref.read(isSignedInProvider));
  ref.listen<bool>(isSignedInProvider, (_, next) => refresh.value = next);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.pools,
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(isSignedInProvider);
      final goingToSignIn = state.matchedLocation == Routes.signIn;
      // A join link is allowed to load even pre-auth; the screen handles it.
      final goingToJoin = state.matchedLocation.startsWith('/join/');

      if (!signedIn && !goingToSignIn && !goingToJoin) return Routes.signIn;
      if (signedIn && goingToSignIn) return Routes.pools;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.pools,
        name: Routes.poolsName,
        builder: (context, state) => const PoolsHomeScreen(),
        routes: [
          GoRoute(
            path: 'create',
            name: Routes.createPoolName,
            builder: (context, state) => const CreatePoolScreen(),
          ),
          GoRoute(
            path: ':poolId',
            name: Routes.poolViewName,
            builder: (context, state) => PoolViewScreen(
              poolId: state.pathParameters['poolId']!,
            ),
            routes: [
              GoRoute(
                path: 'matches/:matchId',
                name: Routes.predictionName,
                builder: (context, state) => PredictionScreen(
                  poolId: state.pathParameters['poolId']!,
                  matchId: state.pathParameters['matchId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.join,
        name: Routes.joinName,
        builder: (context, state) => JoinPoolScreen(
          code: state.pathParameters['code']!,
        ),
      ),
    ],
  );
});
