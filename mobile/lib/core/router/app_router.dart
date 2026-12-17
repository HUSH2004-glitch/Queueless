import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/auth/presentation/login_screen.dart';
import 'package:mobile/features/auth/presentation/register_screen.dart';
import 'package:mobile/features/auth/presentation/splash_screen.dart';
import 'package:mobile/features/auth/presentation/unsupported_role_screen.dart';
import 'package:mobile/features/admin/presentation/admin_shell.dart';
import 'package:mobile/features/dev_gallery/presentation/dev_gallery_screen.dart';
import 'package:mobile/features/discovery/presentation/business_details_screen.dart';
import 'package:mobile/features/discovery/presentation/discovery_screen.dart';
import 'package:mobile/features/home/presentation/customer_shell.dart';
import 'package:mobile/features/home/presentation/owner_shell.dart';
import 'package:mobile/features/profile/presentation/profile_screen.dart';
import 'package:mobile/features/reports/presentation/reports_screens.dart';
import 'package:mobile/features/ticket/presentation/ticket_details_screen.dart';
import 'package:mobile/features/ticket/presentation/ticket_history_screen.dart';

const splashPath = '/splash';
const loginPath = '/login';
const registerPath = '/register';
const discoverPath = '/discover';
const businessPath = '/business';
const ticketsPath = '/tickets';
const profilePath = '/profile';
const reportsPath = '/reports';
const reportsNewPath = '/reports/new';
const ownerHomePath = '/owner';
const adminHomePath = '/admin';
const unsupportedRolePath = '/unsupported';
const devGalleryPath = '/dev/gallery';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (previous, next) => refresh.value++);

  final router = GoRouter(
    initialLocation: splashPath,
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      if (kDebugMode && path == devGalleryPath) {
        return null;
      }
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
      if (user.role == 'CUSTOMER') {
        final reportsRoute =
            path == reportsPath || path.startsWith('$reportsPath/');
        final customerPath =
            path == discoverPath ||
            path.startsWith('$businessPath/') ||
            path == ticketsPath ||
            path.startsWith('$ticketsPath/') ||
            path == profilePath ||
            reportsRoute;
        if (!customerPath) return destination;
      } else if (user.role == 'BUSINESS_OWNER' &&
          path != destination &&
          path != reportsPath &&
          !path.startsWith('$reportsPath/')) {
        return destination;
      } else if (user.role == 'ADMIN' && !path.startsWith(adminHomePath)) {
        return destination;
      } else if (user.role != 'BUSINESS_OWNER' && path != destination) {
        return destination;
      }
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
      ShellRoute(
        builder: (context, state, child) =>
            CustomerShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: discoverPath,
            builder: (context, state) => const DiscoveryScreen(),
          ),
          GoRoute(
            path: '$businessPath/:businessId',
            builder: (context, state) => BusinessDetailsScreen(
              businessId: state.pathParameters['businessId']!,
            ),
          ),
          GoRoute(
            path: ticketsPath,
            builder: (context, state) => const TicketHistoryScreen(),
          ),
          GoRoute(
            path: '$ticketsPath/:ticketId',
            builder: (context, state) => TicketDetailsScreen(
              ticketId: state.pathParameters['ticketId']!,
            ),
          ),
          GoRoute(
            path: profilePath,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: reportsPath,
        builder: (context, state) => const ReportsHomeScreen(),
      ),
      GoRoute(
        path: reportsNewPath,
        builder: (context, state) => ReportFormScreen(
          relatedBusinessId: state.uri.queryParameters['business_id'],
          relatedTicketId: state.uri.queryParameters['ticket_id'],
        ),
      ),
      GoRoute(
        path: '$reportsPath/:reportId',
        builder: (context, state) =>
            ReportDetailScreen(reportId: state.pathParameters['reportId']!),
      ),
      GoRoute(
        path: ownerHomePath,
        builder: (context, state) => const OwnerShell(),
      ),
      GoRoute(path: adminHomePath, builder: (context, state) => const AdminShell()),
      GoRoute(
        path: unsupportedRolePath,
        builder: (context, state) => const UnsupportedRoleScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: devGalleryPath,
          builder: (context, state) => const DevGalleryScreen(),
        ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

String reportCreateLocation({String? businessId, String? ticketId}) {
  final queryParameters = <String, String>{};
  if (businessId != null) queryParameters['business_id'] = businessId;
  if (ticketId != null) queryParameters['ticket_id'] = ticketId;
  return Uri(
    path: reportsNewPath,
    queryParameters: queryParameters.isEmpty ? null : queryParameters,
  ).toString();
}

String _homeForRole(UserProfile user) {
  return switch (user.role) {
    'CUSTOMER' => discoverPath,
    'BUSINESS_OWNER' => ownerHomePath,
    'ADMIN' => adminHomePath,
    _ => unsupportedRolePath,
  };
}
