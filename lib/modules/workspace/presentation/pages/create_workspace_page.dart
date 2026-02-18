import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staffly_v1/config/constants.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/auth/presentation/providers/auth_provider.dart';
import 'package:staffly_v1/modules/workspace/presentation/providers/workspace_provider.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class CreateWorkspacePage extends ConsumerStatefulWidget {
  const CreateWorkspacePage({super.key});

  @override
  ConsumerState<CreateWorkspacePage> createState() =>
      _CreateWorkspacePageState();
}

class _CreateWorkspacePageState extends ConsumerState<CreateWorkspacePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _companyNameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _companyNameController.dispose();
    super.dispose();
  }

  String _generateSlug(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), '-');
  }

  Future<void> _createWorkspace() async {
    if (_formKey.currentState?.validate() ?? false) {
      final user = ref.read(currentUserProvider);
      if (user == null) return;

      await ref
          .read(currentWorkspaceNotifierProvider.notifier)
          .createWorkspace(
            name: _nameController.text.trim(),
            slug: _slugController.text.trim(),
            companyName: _companyNameController.text.trim().isEmpty
                ? null
                : _companyNameController.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspaceState = ref.watch(currentWorkspaceNotifierProvider);

    // Listen for workspace creation success
    ref.listen(currentWorkspaceNotifierProvider, (previous, next) {
      next.whenOrNull(
        data: (workspace) {
          if (workspace != null) {
            context.go(RouteNames.dashboard);
          }
        },
      );
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    Text(
                      'Create your workspace',
                      style: AppTypography.h2,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Set up your company workspace to start managing HR',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Error message
                    workspaceState.maybeWhen(
                      error: (error, _) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.dangerLight,
                            borderRadius: BorderRadius.circular(
                              AppBorderRadius.md,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: AppColors.danger,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  error.toString(),
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      orElse: () => const SizedBox.shrink(),
                    ),

                    // Workspace name
                    SInput(
                      controller: _nameController,
                      label: 'Workspace Name',
                      hint: 'Acme Corporation',
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) {
                        if (_slugController.text.isEmpty) {
                          _slugController.text = _generateSlug(value);
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a workspace name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Slug
                    SInput(
                      controller: _slugController,
                      label: 'Workspace URL',
                      hint: 'acme-corporation',
                      prefixIcon: Icons.link,
                      helperText:
                          'Used for workspace URL (letters, numbers, hyphens only)',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a workspace URL';
                        }
                        if (!RegExp(r'^[a-z0-9-]+$').hasMatch(value)) {
                          return 'Only lowercase letters, numbers, and hyphens allowed';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Company name (optional)
                    SInput(
                      controller: _companyNameController,
                      label: 'Company Name (Optional)',
                      hint: 'Acme Corporation Sdn Bhd',
                      textCapitalization: TextCapitalization.words,
                      helperText: 'Official company name for documents',
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Info card
                    SCard(
                      backgroundColor: AppColors.backgroundSecondary,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'You can customize settings, add employees, and configure leave policies after creating the workspace.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Create button
                    SButton.primary(
                      onPressed: workspaceState.isLoading
                          ? null
                          : _createWorkspace,
                      label: 'Create Workspace',
                      isLoading: workspaceState.isLoading,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Cancel button
                    SButton.ghost(
                      onPressed: workspaceState.isLoading
                          ? null
                          : () {
                              ref.read(authNotifierProvider.notifier).signOut();
                            },
                      label: 'Cancel',
                      isFullWidth: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
