import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/approval/data/models/approval_request_model.dart';

/// Approval Repository - Generic approval workflow engine
class ApprovalRepository {
  final SupabaseService _supabaseService;

  ApprovalRepository(this._supabaseService);

  /// Create approval request
  Future<ApprovalRequest> createApprovalRequest({
    required String workspaceId,
    required String requestType,
    required String requestId,
    required String requesterId,
    int totalLevels = 1,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .insert({
            'workspace_id': workspaceId,
            'request_type': requestType,
            'request_id': requestId,
            'requester_id': requesterId,
            'current_level': 1,
            'total_levels': totalLevels,
            'status': ApprovalStatus.pending,
          })
          .select()
          .single();

      return ApprovalRequest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create approval request: $e');
    }
  }

  /// Get approval request by ID
  Future<ApprovalRequest?> getApprovalRequest(String approvalId) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .select()
          .eq('id', approvalId)
          .maybeSingle();

      if (response == null) return null;
      return ApprovalRequest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get approval request: $e');
    }
  }

  /// Get approval by request ID and type
  Future<ApprovalRequest?> getApprovalByRequest({
    required String requestType,
    required String requestId,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .select()
          .eq('request_type', requestType)
          .eq('request_id', requestId)
          .maybeSingle();

      if (response == null) return null;
      return ApprovalRequest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get approval: $e');
    }
  }

  /// Get pending approvals for workspace
  Future<List<ApprovalRequest>> getPendingApprovals({
    required String workspaceId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .select()
          .eq('workspace_id', workspaceId)
          .eq('status', ApprovalStatus.pending)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => ApprovalRequest.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pending approvals: $e');
    }
  }

  /// Get approvals for requester
  Future<List<ApprovalRequest>> getRequesterApprovals({
    required String requesterId,
    String? status,
    int limit = 50,
  }) async {
    try {
      var query = _supabaseService.client
          .from('approvals')
          .select()
          .eq('requester_id', requesterId);

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => ApprovalRequest.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get requester approvals: $e');
    }
  }

  /// Approve request
  Future<ApprovalRequest> approveRequest({
    required String approvalId,
    required String approverId,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .update({
            'status': ApprovalStatus.approved,
            'approver_id': approverId,
            'decided_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', approvalId)
          .select()
          .single();

      return ApprovalRequest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to approve request: $e');
    }
  }

  /// Reject request
  Future<ApprovalRequest> rejectRequest({
    required String approvalId,
    required String approverId,
    required String reason,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .update({
            'status': ApprovalStatus.rejected,
            'approver_id': approverId,
            'rejection_reason': reason,
            'decided_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', approvalId)
          .select()
          .single();

      return ApprovalRequest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to reject request: $e');
    }
  }

  /// Cancel request (by requester)
  Future<ApprovalRequest> cancelRequest(String approvalId) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .update({
            'status': ApprovalStatus.cancelled,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', approvalId)
          .select()
          .single();

      return ApprovalRequest.fromJson(response);
    } catch (e) {
      throw Exception('Failed to cancel request: $e');
    }
  }

  /// Get approval statistics for workspace
  Future<Map<String, int>> getApprovalStats(String workspaceId) async {
    try {
      final response = await _supabaseService.client
          .from('approvals')
          .select('status')
          .eq('workspace_id', workspaceId);

      final stats = <String, int>{
        'pending': 0,
        'approved': 0,
        'rejected': 0,
        'total': 0,
      };

      for (final row in response as List) {
        final status = row['status'] as String;
        stats[status] = (stats[status] ?? 0) + 1;
        stats['total'] = (stats['total'] ?? 0) + 1;
      }

      return stats;
    } catch (e) {
      return {'pending': 0, 'approved': 0, 'rejected': 0, 'total': 0};
    }
  }
}
