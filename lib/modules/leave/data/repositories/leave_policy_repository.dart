import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/leave/data/models/leave_policy_model.dart';

/// Leave Policy Repository
class LeavePolicyRepository {
  final SupabaseService _supabaseService;

  LeavePolicyRepository(this._supabaseService);

  /// Get all leave policies for workspace
  Future<List<LeavePolicy>> getLeavePolicies(String workspaceId) async {
    try {
      final response = await _supabaseService.client
          .from('leave_policies')
          .select()
          .eq('workspace_id', workspaceId)
          .order('created_at');

      return (response as List)
          .map((json) => LeavePolicy.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get leave policies: $e');
    }
  }

  /// Get leave policy by ID
  Future<LeavePolicy?> getLeavePolicyById(String policyId) async {
    try {
      final response = await _supabaseService.client
          .from('leave_policies')
          .select()
          .eq('id', policyId)
          .maybeSingle();

      if (response == null) return null;
      return LeavePolicy.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get leave policy: $e');
    }
  }

  /// Create leave policy
  Future<LeavePolicy> createLeavePolicy({
    required String workspaceId,
    required String name,
    required String leaveType,
    required double daysPerYear,
    String accrualMethod = 'annual',
    bool carryForwardEnabled = false,
    double? carryForwardMaxDays,
    int? carryForwardExpiryMonths,
    bool halfDayAllowed = true,
    int minNoticeDays = 1,
    int? maxConsecutiveDays,
    bool requiresAttachment = false,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('leave_policies')
          .insert({
            'workspace_id': workspaceId,
            'name': name,
            'leave_type': leaveType,
            'days_per_year': daysPerYear,
            'accrual_method': accrualMethod,
            'carry_forward_enabled': carryForwardEnabled,
            'carry_forward_max_days': carryForwardMaxDays,
            'carry_forward_expiry_months': carryForwardExpiryMonths,
            'half_day_allowed': halfDayAllowed,
            'min_notice_days': minNoticeDays,
            'max_consecutive_days': maxConsecutiveDays,
            'requires_attachment': requiresAttachment,
          })
          .select()
          .single();

      return LeavePolicy.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create leave policy: $e');
    }
  }

  /// Update leave policy
  Future<LeavePolicy> updateLeavePolicy(LeavePolicy policy) async {
    try {
      final response = await _supabaseService.client
          .from('leave_policies')
          .update({
            'name': policy.name,
            'leave_type': policy.leaveType,
            'days_per_year': policy.daysPerYear,
            'accrual_method': policy.accrualMethod,
            'carry_forward_enabled': policy.carryForwardEnabled,
            'carry_forward_max_days': policy.carryForwardMaxDays,
            'carry_forward_expiry_months': policy.carryForwardExpiryMonths,
            'half_day_allowed': policy.halfDayAllowed,
            'min_notice_days': policy.minNoticeDays,
            'max_consecutive_days': policy.maxConsecutiveDays,
            'requires_attachment': policy.requiresAttachment,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', policy.id)
          .select()
          .single();

      return LeavePolicy.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update leave policy: $e');
    }
  }

  /// Delete leave policy
  Future<void> deleteLeavePolicy(String policyId) async {
    try {
      await _supabaseService.client
          .from('leave_policies')
          .delete()
          .eq('id', policyId);
    } catch (e) {
      throw Exception('Failed to delete leave policy: $e');
    }
  }
}
