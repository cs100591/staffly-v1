import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/workspace/data/models/workspace_model.dart';
import 'package:staffly_v1/modules/workspace/data/repositories/workspace_repository.dart';

/// Workspace Repository Provider
final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  final supabaseService = SupabaseService();
  return WorkspaceRepository(supabaseService);
});

/// Current Workspace Provider
final currentWorkspaceProvider = StreamProvider<Workspace?>((ref) async* {
  final repository = ref.watch(workspaceRepositoryProvider);
  final supabase = SupabaseService();
  final userId = supabase.currentUser?.id;

  if (userId == null) {
    yield null;
    return;
  }

  // Initial fetch
  final workspace = await repository.getCurrentWorkspace(userId);
  yield workspace;
});

/// Workspace Notifier
class WorkspaceNotifier extends StateNotifier<AsyncValue<Workspace?>> {
  final WorkspaceRepository _repository;
  final String _userId;

  WorkspaceNotifier(this._repository, this._userId)
    : super(const AsyncValue.loading()) {
    _loadWorkspace();
  }

  Future<void> _loadWorkspace() async {
    try {
      final workspace = await _repository.getCurrentWorkspace(_userId);
      state = AsyncValue.data(workspace);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Create new workspace
  Future<void> createWorkspace({
    required String name,
    required String slug,
    String? companyName,
    String timezone = 'Asia/Kuala_Lumpur',
    String countryCode = 'MY',
    String currency = 'MYR',
  }) async {
    state = const AsyncValue.loading();

    try {
      final workspace = await _repository.createWorkspace(
        name: name,
        slug: slug,
        userId: _userId,
        companyName: companyName,
        timezone: timezone,
        countryCode: countryCode,
        currency: currency,
      );
      state = AsyncValue.data(workspace);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Update workspace
  Future<void> updateWorkspace(Workspace workspace) async {
    state = const AsyncValue.loading();

    try {
      final updated = await _repository.updateWorkspace(workspace);
      state = AsyncValue.data(updated);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Check if user has workspace
  Future<bool> hasWorkspace() async {
    return await _repository.hasWorkspace(_userId);
  }

  /// Refresh workspace
  Future<void> refresh() async {
    await _loadWorkspace();
  }
}

/// Workspace Notifier Provider
final workspaceNotifierProvider =
    StateNotifierProvider.family<
      WorkspaceNotifier,
      AsyncValue<Workspace?>,
      String
    >((ref, userId) {
      final repository = ref.watch(workspaceRepositoryProvider);
      return WorkspaceNotifier(repository, userId);
    });

/// Current workspace notifier (using current user)
final currentWorkspaceNotifierProvider =
    StateNotifierProvider<WorkspaceNotifier, AsyncValue<Workspace?>>((ref) {
      final repository = ref.watch(workspaceRepositoryProvider);
      final supabase = SupabaseService();
      final userId = supabase.currentUser?.id ?? '';
      return WorkspaceNotifier(repository, userId);
    });
