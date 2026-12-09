import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/auth/presentation/login_screen.dart';
import 'package:mobile/features/auth/presentation/register_screen.dart';
import 'package:mobile/features/auth/presentation/splash_screen.dart';
import 'package:mobile/features/auth/presentation/unsupported_role_screen.dart';
import 'package:mobile/features/home/presentation/home_screen.dart';

const splashPath = '/splash';
const loginPath = '/login';
const registerPath = '/register';
const customerHomePath = '/customer';
const ownerHomePath = '/owner';
const unsupportedRolePath = '/unsupported';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (previous, next) => refresh.value++);

  final router = GoRouter(
    initialLocation: splashPath,
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final auth = ref.read(authProvider);
      if (auth.isLoading || auth.hasError) {
        return path == splashPath ? null : splashPath;
      }

      final user = auth.asData?.value;
      if (user == null) {
        if (path == splashPath) return loginPath;
        return path == loginPath || path == registerPath ? null : loginPath;
      }

      final destination = _homeForRole(user);
      if (path == splashPath || path == loginPath || path == registerPath) {
        return destination;
      }
      if (path != destination) return destination;
      return null;
    },
    routes: [
      GoRoute(
        path: splashPath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: loginPath,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: registerPath,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: customerHomePath,
        builder: (context, state) => const HomeScreen(isOwner: false),
      ),
      GoRoute(
        path: ownerHomePath,
        builder: (context, state) => const HomeScreen(isOwner: true),
      ),
      GoRoute(
        path: unsupportedRolePath,
        builder: (context, state) => const UnsupportedRoleScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

String _homeForRole(UserProfile user) {
  return switch (user.role) {
    'CUSTOMER' => customerHomePath,
    'BUSINESS_OWNER' => ownerHomePath,
    _ => unsupportedRolePath,
  };
}
