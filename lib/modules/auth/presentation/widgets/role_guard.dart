import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staffly_v1/config/constants.dart';
import 'package:staffly_v1/modules/auth/presentation/providers/auth_provider.dart';

/// Role-based access control widget
///
/// Usage:
/// ```dart
/// RoleGuard(
///   allowedRoles: [UserRoles.admin, UserRoles.manager],
///   child: AdminOnlyWidget(),
///   fallback: AccessDeniedWidget(),
/// )
/// ```
class RoleGuard extends ConsumerWidget {
  final List<String> allowedRoles;
  final Widget child;
  final Widget? fallback;

  const RoleGuard({
    super.key,
    required this.allowedRoles,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userRole = ref.watch(currentUserRoleProvider);

    if (userRole == null) {
      return fallback ?? const SizedBox.shrink();
    }

    if (allowedRoles.contains(userRole)) {
      return child;
    }

    return fallback ?? const AccessDeniedWidget();
  }
}

/// Widget shown when access is denied
class AccessDeniedWidget extends StatelessWidget {
  const AccessDeniedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Access Denied',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'You don\'t have permission to access this resource',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

/// Current user role provider
final currentUserRoleProvider = Provider<String?>((ref) {
  // This will be populated when we fetch the employee profile
  // For now, return admin as default for the first user
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser != null) {
    // In a real implementation, this would come from the employee record
    // For now, we'll default to admin for the first user
    return UserRoles.admin;
  }
  return null;
});

/// Check if user has specific role
final hasRoleProvider = Provider.family<bool, String>((ref, role) {
  final userRole = ref.watch(currentUserRoleProvider);
  return userRole == role;
});

/// Check if user is admin
final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(hasRoleProvider(UserRoles.admin));
});

/// Check if user is manager or admin
final isManagerOrAdminProvider = Provider<bool>((ref) {
  final userRole = ref.watch(currentUserRoleProvider);
  return userRole == UserRoles.admin || userRole == UserRoles.manager;
});

/// Permission check provider
final hasPermissionProvider = Provider.family<bool, Permission>((
  ref,
  permission,
) {
  final userRole = ref.watch(currentUserRoleProvider);
  if (userRole == null) return false;

  switch (userRole) {
    case UserRoles.admin:
      return true; // Admin has all permissions
    case UserRoles.manager:
      return permission.managerAllowed;
    case UserRoles.employee:
      return permission.employeeAllowed;
    default:
      return false;
  }
});

/// Permission enum
enum Permission {
  // Workspace
  manageWorkspace(employeeAllowed: false, managerAllowed: false),
  viewWorkspace(employeeAllowed: true, managerAllowed: true),

  // Employees
  manageEmployees(employeeAllowed: false, managerAllowed: true),
  viewEmployees(employeeAllowed: false, managerAllowed: true),

  // Leave
  manageLeavePolicies(employeeAllowed: false, managerAllowed: false),
  applyLeave(employeeAllowed: true, managerAllowed: true),
  approveLeave(employeeAllowed: false, managerAllowed: true),
  viewAllLeaves(employeeAllowed: false, managerAllowed: true),

  // Attendance
  checkInOut(employeeAllowed: true, managerAllowed: true),
  viewAllAttendance(employeeAllowed: false, managerAllowed: true),
  approveOvertime(employeeAllowed: false, managerAllowed: true),

  // Expense
  submitExpense(employeeAllowed: true, managerAllowed: true),
  approveExpense(employeeAllowed: false, managerAllowed: true),
  viewAllExpenses(employeeAllowed: false, managerAllowed: true),

  // Reports
  viewReports(employeeAllowed: false, managerAllowed: true),
  exportData(employeeAllowed: false, managerAllowed: false),

  // Billing
  manageBilling(employeeAllowed: false, managerAllowed: false);

  final bool employeeAllowed;
  final bool managerAllowed;

  const Permission({
    required this.employeeAllowed,
    required this.managerAllowed,
  });
}

/// Role badge widget
class RoleBadge extends StatelessWidget {
  final String role;
  final bool small;

  const RoleBadge({super.key, required this.role, this.small = false});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (role) {
      case UserRoles.admin:
        backgroundColor = Colors.purple.shade100;
        textColor = Colors.purple.shade800;
        break;
      case UserRoles.manager:
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
        break;
      case UserRoles.employee:
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
      default:
        backgroundColor = Colors.grey.shade200;
        textColor = Colors.grey.shade800;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        UserRoles.labels[role] ?? role,
        style: TextStyle(
          color: textColor,
          fontSize: small ? 11 : 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
