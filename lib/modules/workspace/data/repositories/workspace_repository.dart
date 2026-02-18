import 'dart:typed_data';
import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/workspace/data/models/workspace_model.dart';

/// Workspace Repository - Handles all workspace operations
class WorkspaceRepository {
  final SupabaseService _supabaseService;

  WorkspaceRepository(this._supabaseService);

  /// Get current workspace for user
  Future<Workspace?> getCurrentWorkspace(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('employees')
          .select('workspace_id')
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null || response['workspace_id'] == null) {
        return null;
      }

      final workspaceId = response['workspace_id'] as String;

      return await getWorkspaceById(workspaceId);
    } catch (e) {
      throw Exception('Failed to get current workspace: $e');
    }
  }

  /// Get workspace by ID
  Future<Workspace?> getWorkspaceById(String workspaceId) async {
    try {
      final response = await _supabaseService.client
          .from('workspaces')
          .select()
          .eq('id', workspaceId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return Workspace.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get workspace: $e');
    }
  }

  /// Get workspace by slug
  Future<Workspace?> getWorkspaceBySlug(String slug) async {
    try {
      final response = await _supabaseService.client
          .from('workspaces')
          .select()
          .eq('slug', slug)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return Workspace.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get workspace: $e');
    }
  }

  /// Create new workspace
  Future<Workspace> createWorkspace({
    required String name,
    required String slug,
    required String userId,
    String? companyName,
    String timezone = 'Asia/Kuala_Lumpur',
    String countryCode = 'MY',
    String currency = 'MYR',
  }) async {
    try {
      // Check if slug is already taken
      final existing = await getWorkspaceBySlug(slug);
      if (existing != null) {
        throw Exception('Workspace slug is already taken');
      }

      // Create workspace
      final response = await _supabaseService.client
          .from('workspaces')
          .insert({
            'name': name,
            'slug': slug,
            'company_name': companyName,
            'timezone': timezone,
            'country_code': countryCode,
            'currency': currency,
            'plan': 'free',
            'max_employees': 5,
          })
          .select()
          .single();

      final workspace = Workspace.fromJson(response);

      // Update employee record with workspace_id
      await _supabaseService.client
          .from('employees')
          .update({'workspace_id': workspace.id})
          .eq('user_id', userId);

      // Create default workspace settings
      await _supabaseService.client.from('workspace_settings').insert({
        'workspace_id': workspace.id,
      });

      // Create default leave policies
      await _createDefaultLeavePolicies(workspace.id);

      return workspace;
    } catch (e) {
      throw Exception('Failed to create workspace: $e');
    }
  }

  /// Update workspace
  Future<Workspace> updateWorkspace(Workspace workspace) async {
    try {
      final response = await _supabaseService.client
          .from('workspaces')
          .update({
            'name': workspace.name,
            'company_name': workspace.companyName,
            'company_logo_url': workspace.companyLogoUrl,
            'timezone': workspace.timezone,
            'country_code': workspace.countryCode,
            'currency': workspace.currency,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', workspace.id)
          .select()
          .single();

      return Workspace.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update workspace: $e');
    }
  }

  /// Upload company logo
  Future<String> uploadLogo({
    required String workspaceId,
    required Uint8List file,
    String? contentType,
  }) async {
    try {
      final path = 'logos/$workspaceId/logo.png';

      final url = await _supabaseService.uploadFile(
        bucket: 'workspace-assets',
        path: path,
        file: file,
        contentType: contentType,
      );

      // Update workspace with logo URL
      await _supabaseService.client
          .from('workspaces')
          .update({'company_logo_url': url})
          .eq('id', workspaceId);

      return url;
    } catch (e) {
      throw Exception('Failed to upload logo: $e');
    }
  }

  /// Check if user has workspace
  Future<bool> hasWorkspace(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('employees')
          .select('workspace_id')
          .eq('user_id', userId)
          .maybeSingle();

      return response != null && response['workspace_id'] != null;
    } catch (e) {
      return false;
    }
  }

  /// Create default leave policies for new workspace
  Future<void> _createDefaultLeavePolicies(String workspaceId) async {
    final policies = [
      {
        'workspace_id': workspaceId,
        'name': 'Annual Leave',
        'leave_type': 'annual',
        'days_per_year': 14,
        'accrual_method': 'annual',
        'carry_forward_enabled': true,
        'carry_forward_max_days': 5,
        'half_day_allowed': true,
      },
      {
        'workspace_id': workspaceId,
        'name': 'Sick Leave',
        'leave_type': 'sick',
        'days_per_year': 14,
        'accrual_method': 'annual',
        'carry_forward_enabled': false,
        'half_day_allowed': true,
        'requires_attachment': true,
      },
      {
        'workspace_id': workspaceId,
        'name': 'Hospitalization',
        'leave_type': 'hospitalization',
        'days_per_year': 60,
        'accrual_method': 'annual',
        'carry_forward_enabled': false,
        'requires_attachment': true,
      },
    ];

    for (final policy in policies) {
      await _supabaseService.client.from('leave_policies').insert(policy);
    }
  }
}
