/// App Constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Staffly';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Quiet professional HR tool';

  // Default Settings
  static const String defaultTimezone = 'Asia/Kuala_Lumpur';
  static const String defaultCurrency = 'MYR';
  static const String defaultCountry = 'MY';

  // Limits
  static const int maxEmployeesFree = 5;
  static const int maxEmployeesStarter = 25;
  static const int maxEmployeesPro = 100;
  static const int maxFileSizeMB = 10;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Timeouts
  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;

  // Cache
  static const Duration cacheDuration = Duration(hours: 1);
  static const Duration tokenRefreshThreshold = Duration(minutes: 5);
}

/// API Endpoints (if needed for external APIs)
class ApiEndpoints {
  ApiEndpoints._();

  // Supabase is handled via SDK, these are for external services
  static const String stripeBase = 'https://api.stripe.com/v1';
}

/// Storage Keys
class StorageKeys {
  StorageKeys._();

  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String workspaceId = 'workspace_id';
  static const String fcmToken = 'fcm_token';
  static const String theme = 'theme';
  static const String onboardingComplete = 'onboarding_complete';
}

/// Route Names
class RouteNames {
  RouteNames._();

  // Auth
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String onboarding = '/onboarding';

  // Main
  static const String dashboard = '/dashboard';
  static const String leave = '/leave';
  static const String attendance = '/attendance';
  static const String expense = '/expense';
  static const String profile = '/profile';

  // Admin
  static const String people = '/people';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String billing = '/billing';
}

/// Leave Types (MY/SG Common)
class LeaveTypes {
  LeaveTypes._();

  static const String annual = 'annual';
  static const String sick = 'sick';
  static const String hospitalization = 'hospitalization';
  static const String maternity = 'maternity';
  static const String paternity = 'paternity';
  static const String unpaid = 'unpaid';
  static const String compassionate = 'compassionate';
  static const String marriage = 'marriage';
  static const String publicHoliday = 'public_holiday';
  static const String other = 'other';

  static const Map<String, String> labels = {
    annual: 'Annual Leave',
    sick: 'Sick Leave',
    hospitalization: 'Hospitalization',
    maternity: 'Maternity Leave',
    paternity: 'Paternity Leave',
    unpaid: 'Unpaid Leave',
    compassionate: 'Compassionate Leave',
    marriage: 'Marriage Leave',
    publicHoliday: 'Public Holiday',
    other: 'Other',
  };
}

/// User Roles
class UserRoles {
  UserRoles._();

  static const String admin = 'admin';
  static const String manager = 'manager';
  static const String employee = 'employee';

  static const Map<String, String> labels = {
    admin: 'Administrator',
    manager: 'Manager',
    employee: 'Employee',
  };
}

/// Request Status
class RequestStatus {
  RequestStatus._();

  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String cancelled = 'cancelled';
  static const String withdrawn = 'withdrawn';

  static const Map<String, String> labels = {
    pending: 'Pending',
    approved: 'Approved',
    rejected: 'Rejected',
    cancelled: 'Cancelled',
    withdrawn: 'Withdrawn',
  };
}

/// Subscription Plans
class SubscriptionPlans {
  SubscriptionPlans._();

  static const String free = 'free';
  static const String starter = 'starter';
  static const String pro = 'pro';
  static const String enterprise = 'enterprise';

  static const Map<String, Map<String, dynamic>> details = {
    free: {
      'name': 'Free',
      'maxEmployees': 5,
      'price': 0,
      'features': [
        'Basic leave management',
        'Attendance tracking',
        '5 employees',
      ],
    },
    starter: {
      'name': 'Starter',
      'maxEmployees': 25,
      'price': 29,
      'features': [
        'All Free features',
        'Expense claims',
        'Reports',
        '25 employees',
      ],
    },
    pro: {
      'name': 'Pro',
      'maxEmployees': 100,
      'price': 99,
      'features': [
        'All Starter features',
        'Advanced reporting',
        'API access',
        '100 employees',
      ],
    },
  };
}
