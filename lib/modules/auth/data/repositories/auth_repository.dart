import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:staffly_v1/core/services/supabase_service.dart';

/// Auth Repository - Handles all authentication operations
class AuthRepository {
  final SupabaseService _supabaseService;

  AuthRepository(this._supabaseService);

  SupabaseClient get _client => _supabaseService.client;

  /// Get current auth state stream
  Stream<AuthState> get authStateChanges => _supabaseService.authStateChanges;

  /// Get current user
  User? get currentUser => _supabaseService.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _supabaseService.isAuthenticated;

  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      final response = await _supabaseService.signUp(
        email: email,
        password: password,
        data: {'first_name': firstName, 'last_name': lastName},
      );

      // Create user profile in employees table if user was created
      if (response.user != null) {
        await _createUserProfile(
          userId: response.user!.id,
          email: email,
          firstName: firstName,
          lastName: lastName,
        );
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabaseService.signIn(email: email, password: password);
  }

  /// Sign out
  Future<void> signOut() async {
    await _supabaseService.signOut();
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    await _supabaseService.resetPassword(email);
  }

  /// Update password
  Future<void> updatePassword(String newPassword) async {
    await _supabaseService.updatePassword(newPassword);
  }

  /// Resend verification email
  Future<void> resendVerificationEmail(String email) async {
    await _supabaseService.resendVerificationEmail(email);
  }

  /// Create user profile in database
  Future<void> _createUserProfile({
    required String userId,
    required String email,
    required String firstName,
    required String lastName,
  }) async {
    try {
      await _client.from('employees').insert({
        'user_id': userId,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'status': 'active',
        'role': 'admin', // First user is admin
      });
    } catch (e) {
      // If employee creation fails, we should ideally rollback the auth user
      // But for now, we'll just throw the error
      throw Exception('Failed to create user profile: $e');
    }
  }

  /// Check if user has completed onboarding
  Future<bool> hasCompletedOnboarding(String userId) async {
    try {
      final response = await _client
          .from('employees')
          .select('workspace_id')
          .eq('user_id', userId)
          .maybeSingle();

      return response != null && response['workspace_id'] != null;
    } catch (e) {
      return false;
    }
  }
}
