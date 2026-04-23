import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/activities/add_activity_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String home = '/';
  static const String addActivity = '/activities/new';
}

GoRouter buildAppRouter(Ref ref) {
  final _RouterNotifier refreshNotifier = _RouterNotifier(ref);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refreshNotifier,
    redirect: (BuildContext context, GoRouterState state) {
      final AuthStatus status = ref.read(authControllerProvider).status;
      if (status == AuthStatus.unknown) return null;

      final bool atLogin = state.matchedLocation == AppRoutes.login;
      if (status == AuthStatus.unauthenticated && !atLogin) {
        return AppRoutes.login;
      }
      if (status == AuthStatus.authenticated && atLogin) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.addActivity,
        builder: (BuildContext context, GoRouterState state) =>
            const AddActivityScreen(),
      ),
    ],
  );
}

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authControllerProvider,
      (AuthState? previous, AuthState next) {
        if (previous?.status != next.status) notifyListeners();
      },
    );
  }

  final Ref _ref;
}
