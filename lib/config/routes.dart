import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staffly_v1/config/constants.dart';
import 'package:staffly_v1/modules/auth/presentation/pages/login_page.dart';
import 'package:staffly_v1/modules/auth/presentation/pages/register_page.dart';
import 'package:staffly_v1/modules/auth/presentation/providers/auth_provider.dart';
import 'package:staffly_v1/modules/workspace/presentation/pages/create_workspace_page.dart';

/// Router configuration provider
final routerProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: RouteNames.login,
    debugLogDiagnostics: true,
    refreshListenable: RouterRefreshStream(authRepository.authStateChanges),
    redirect: (context, state) {
      final isAuthenticated = ref.read(isAuthenticatedProvider);
      final isAuthRoute =
          state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.register ||
          state.matchedLocation == RouteNames.forgotPassword;

      final isWorkspaceRoute = state.matchedLocation == '/create-workspace';

      // If not authenticated and not on auth route, redirect to login
      if (!isAuthenticated && !isAuthRoute) {
        return RouteNames.login;
      }

      // If authenticated and on auth route, redirect to dashboard (or create workspace)
      if (isAuthenticated && isAuthRoute) {
        // TODO: Check if user has workspace, if not redirect to create workspace
        return RouteNames.dashboard;
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Forgot Password - Coming Soon')),
        ),
      ),

      // Workspace routes
      GoRoute(
        path: '/create-workspace',
        builder: (context, state) => const CreateWorkspacePage(),
      ),

      // Main routes
      GoRoute(
        path: RouteNames.dashboard,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Dashboard - Coming Soon')),
        ),
      ),
      // TODO: Add other routes as modules are built
    ],
  );
});

/// Router refresh stream for auth state changes
class RouterRefreshStream extends ChangeNotifier {
  RouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}
