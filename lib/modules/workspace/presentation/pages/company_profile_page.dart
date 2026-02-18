import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/workspace/data/models/workspace_model.dart';
import 'package:staffly_v1/modules/workspace/presentation/providers/workspace_provider.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class CompanyProfilePage extends ConsumerStatefulWidget {
  const CompanyProfilePage({super.key});

  @override
  ConsumerState<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends ConsumerState<CompanyProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  File? _logoFile;
  Uint8List? _logoBytes;
  bool _isUploadingLogo = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadWorkspaceData();
  }

  void _loadWorkspaceData() {
    final workspaceAsync = ref.read(currentWorkspaceNotifierProvider);
    workspaceAsync.whenOrNull(
      data: (workspace) {
        if (workspace != null) {
          _nameController.text = workspace.name;
          _companyNameController.text = workspace.companyName ?? '';
        }
      },
    );
  }

  Future<void> _pickLogo() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _logoFile = File(pickedFile.path);
          _logoBytes = bytes;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _uploadLogo(String workspaceId) async {
    if (_logoBytes == null) return;

    setState(() {
      _isUploadingLogo = true;
    });

    try {
      final repository = ref.read(workspaceRepositoryProvider);
      await repository.uploadLogo(
        workspaceId: workspaceId,
        file: _logoBytes!,
        contentType: 'image/png',
      );

      // Refresh workspace data
      await ref.read(currentWorkspaceNotifierProvider.notifier).refresh();

      setState(() {
        _logoFile = null;
        _logoBytes = null;
        _isUploadingLogo = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logo uploaded successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      setState(() {
        _isUploadingLogo = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload logo: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final workspaceAsync = ref.read(currentWorkspaceNotifierProvider);
      final currentWorkspace = workspaceAsync.value;

      if (currentWorkspace == null) {
        throw Exception('No workspace found');
      }

      // Upload logo if changed
      if (_logoBytes != null) {
        await _uploadLogo(currentWorkspace.id);
      }

      // Update workspace
      final updatedWorkspace = currentWorkspace.copyWith(
        name: _nameController.text.trim(),
        companyName: _companyNameController.text.trim().isEmpty
            ? null
            : _companyNameController.text.trim(),
      );

      await ref
          .read(currentWorkspaceNotifierProvider.notifier)
          .updateWorkspace(updatedWorkspace);

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save profile: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspaceAsync = ref.watch(currentWorkspaceNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Company Profile')),
      body: workspaceAsync.when(
        data: (workspace) {
          if (workspace == null) {
            return const Center(child: Text('No workspace found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo section
                  Center(
                    child: Column(
                      children: [
                        // Logo preview
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(
                              AppBorderRadius.lg,
                            ),
                            border: Border.all(color: AppColors.border),
                            image: _logoBytes != null
                                ? DecorationImage(
                                    image: MemoryImage(_logoBytes!),
                                    fit: BoxFit.cover,
                                  )
                                : workspace.companyLogoUrl != null
                                ? DecorationImage(
                                    image: NetworkImage(
                                      workspace.companyLogoUrl!,
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child:
                              _logoBytes == null &&
                                  workspace.companyLogoUrl == null
                              ? const Icon(
                                  Icons.business,
                                  size: 48,
                                  color: AppColors.textMuted,
                                )
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Upload button
                        SButton.outline(
                          onPressed: _isUploadingLogo ? null : _pickLogo,
                          label: _isUploadingLogo
                              ? 'Uploading...'
                              : 'Change Logo',
                          isLoading: _isUploadingLogo,
                          icon: Icons.camera_alt,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Recommended: 512x512px, PNG or JPG',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Form fields
                  SInput(
                    controller: _nameController,
                    label: 'Workspace Name',
                    hint: 'Acme Corporation',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Workspace name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  SInput(
                    controller: _companyNameController,
                    label: 'Company Name',
                    hint: 'Acme Corporation Sdn Bhd',
                    helperText:
                        'Official company name for documents and reports',
                  ),
                  const SizedBox(height: AppSpacing.md),

                  SInput(
                    controller: _addressController,
                    label: 'Company Address',
                    hint: '123 Business Street, Kuala Lumpur',
                    maxLines: 3,
                    helperText: 'Optional - used on official documents',
                  ),
                  const SizedBox(height: AppSpacing.md),

                  SInput(
                    controller: _phoneController,
                    label: 'Contact Phone',
                    hint: '+60 12-345 6789',
                    keyboardType: TextInputType.phone,
                    helperText: 'Optional - for HR contact',
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Workspace info card
                  SCard(
                    backgroundColor: AppColors.backgroundSecondary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Workspace Information', style: AppTypography.h4),
                        const SizedBox(height: AppSpacing.md),
                        _buildInfoRow('Workspace URL', workspace.slug),
                        _buildInfoRow('Timezone', workspace.timezone),
                        _buildInfoRow('Currency', workspace.currency),
                        _buildInfoRow('Plan', workspace.plan.toUpperCase()),
                        _buildInfoRow(
                          'Max Employees',
                          '${workspace.maxEmployees}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Save button
                  SButton.primary(
                    onPressed: _isSaving ? null : _saveProfile,
                    label: 'Save Changes',
                    isLoading: _isSaving,
                    isFullWidth: true,
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(value, style: AppTypography.body),
        ],
      ),
    );
  }
}
