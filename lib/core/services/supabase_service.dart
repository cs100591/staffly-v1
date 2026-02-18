import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

/// Supabase Configuration
///
/// IMPORTANT: Replace these with your actual Supabase credentials
/// from your Supabase project settings (Singapore region)
class SupabaseConfig {
  SupabaseConfig._();

  // TODO: Replace with your actual Supabase URL
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';

  // TODO: Replace with your actual Supabase Anon Key
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
}

/// Supabase Service - Singleton for database and auth operations
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late final SupabaseClient _client;
  bool _initialized = false;

  /// Initialize Supabase
  Future<void> initialize() async {
    if (_initialized) return;

    // Skip initialization if credentials are not set (development mode)
    if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL' ||
        SupabaseConfig.supabaseAnonKey == 'YOUR_SUPABASE_ANON_KEY') {
      if (kDebugMode) {
        print('Supabase: Skipping initialization - credentials not configured');
      }
      return;
    }

    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        debug: kDebugMode,
      );

      _client = Supabase.instance.client;
      _initialized = true;

      // Set up auth state listener
      _setupAuthListener();
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Failed to initialize - $e');
      }
      // Don't throw in debug mode - allow app to run without backend
    }
  }

  /// Get Supabase client
  SupabaseClient get client {
    if (!_initialized) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }
    return _client;
  }

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Get current session
  Session? get currentSession => _client.auth.currentSession;

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  /// Auth state changes stream
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    try {
      return await _client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Update password
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      return await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Resend email verification
  Future<void> resendVerificationEmail(String email) async {
    try {
      await _client.auth.resend(type: OtpType.signup, email: email);
    } on AuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Upload file to storage
  Future<String> uploadFile({
    required String bucket,
    required String path,
    required Uint8List file,
    String? contentType,
  }) async {
    try {
      await _client.storage
          .from(bucket)
          .uploadBinary(
            path,
            file,
            fileOptions: FileOptions(contentType: contentType),
          );

      return _client.storage.from(bucket).getPublicUrl(path);
    } on StorageException catch (e) {
      throw Exception('Upload failed: ${e.message}');
    }
  }

  /// Delete file from storage
  Future<void> deleteFile({
    required String bucket,
    required String path,
  }) async {
    try {
      await _client.storage.from(bucket).remove([path]);
    } on StorageException catch (e) {
      throw Exception('Delete failed: ${e.message}');
    }
  }

  /// Set up auth state listener
  void _setupAuthListener() {
    _client.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      switch (event) {
        case AuthChangeEvent.signedIn:
          debugPrint('User signed in: ${session?.user.id}');
          break;
        case AuthChangeEvent.signedOut:
          debugPrint('User signed out');
          break;
        case AuthChangeEvent.userUpdated:
          debugPrint('User updated: ${session?.user.id}');
          break;
        case AuthChangeEvent.passwordRecovery:
          debugPrint('Password recovery initiated');
          break;
        case AuthChangeEvent.tokenRefreshed:
          debugPrint('Token refreshed');
          break;
        case AuthChangeEvent.userDeleted:
          debugPrint('User deleted');
          break;
        default:
          break;
      }
    });
  }

  /// Handle auth errors
  Exception _handleAuthError(AuthException error) {
    String message;

    switch (error.statusCode) {
      case '400':
        message = 'Invalid email or password format';
        break;
      case '401':
        message = 'Invalid credentials';
        break;
      case '403':
        message = 'Access denied';
        break;
      case '404':
        message = 'User not found';
        break;
      case '409':
        message = 'Email already registered';
        break;
      case '422':
        message = 'Invalid input data';
        break;
      case '429':
        message = 'Too many requests. Please try again later';
        break;
      default:
        message = error.message;
    }

    return Exception(message);
  }
}

/// Extension for easier access
extension SupabaseExtension on SupabaseClient {
  /// Workspaces table
  PostgrestQueryBuilder<dynamic> get workspaces => from('workspaces');

  /// Employees table
  PostgrestQueryBuilder<dynamic> get employees => from('employees');

  /// Leave policies table
  PostgrestQueryBuilder<dynamic> get leavePolicies => from('leave_policies');

  /// Leave requests table
  PostgrestQueryBuilder<dynamic> get leaveRequests => from('leave_requests');

  /// Leave balances table
  PostgrestQueryBuilder<dynamic> get leaveBalances => from('leave_balances');

  /// Leave transactions table
  PostgrestQueryBuilder<dynamic> get leaveTransactions =>
      from('leave_transactions');

  /// Attendance records table
  PostgrestQueryBuilder<dynamic> get attendance => from('attendance_records');

  /// Overtime requests table
  PostgrestQueryBuilder<dynamic> get overtimeRequests =>
      from('overtime_requests');

  /// Expenses table
  PostgrestQueryBuilder<dynamic> get expenses => from('expenses');

  /// Approvals table
  PostgrestQueryBuilder<dynamic> get approvals => from('approvals');

  /// Holidays table
  PostgrestQueryBuilder<dynamic> get holidays => from('holidays');

  /// Audit logs table
  PostgrestQueryBuilder<dynamic> get auditLogs => from('audit_logs');
}
