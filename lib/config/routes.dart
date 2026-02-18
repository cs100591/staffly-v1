import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staffly_v1/config/constants.dart';
import 'package:staffly_v1/modules/auth/presentation/pages/login_page.dart';
import 'package:staffly_v1/modules/auth/presentation/pages/register_page.dart';
import 'package:staffly_v1/modules/dashboard/presentation/pages/dashboard_page.dart';
import 'package:staffly_v1/modules/workspace/presentation/pages/create_workspace_page.dart';

/// Router configuration provider
///
/// NOTE: Authentication is currently disabled for development/testing.
/// To re-enable auth, uncomment the auth-related lines below.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation:
        RouteNames.dashboard, // Skip login, go straight to dashboard
    debugLogDiagnostics: true,
    routes: [
      // Auth routes (still accessible but not enforced)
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
        builder: (context, state) => const DashboardPage(),
      ),
      // TODO: Add other routes as modules are built
    ],
  );
});
