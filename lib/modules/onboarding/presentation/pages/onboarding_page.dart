import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staffly_v1/config/constants.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _currentStep = 0;
  final int _totalSteps = 6;

  // Step 1: Account (already done via auth)
  // Step 2: Workspace
  final _workspaceNameController = TextEditingController();
  final _companyNameController = TextEditingController();

  // Step 3: Leave Policy
  String? _selectedLeaveType;
  final _annualLeaveDaysController = TextEditingController(text: '14');

  // Step 4: Employee
  final _employeeFirstNameController = TextEditingController();
  final _employeeLastNameController = TextEditingController();
  final _employeeEmailController = TextEditingController();

  // Step 5: Opening Balance
  final _openingBalanceController = TextEditingController();

  @override
  void dispose() {
    _workspaceNameController.dispose();
    _companyNameController.dispose();
    _annualLeaveDaysController.dispose();
    _employeeFirstNameController.dispose();
    _employeeLastNameController.dispose();
    _employeeEmailController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      _completeOnboarding();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _completeOnboarding() {
    // TODO: Save all onboarding data
    context.go(RouteNames.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Row(
                    children: List.generate(_totalSteps, (index) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(
                            right: index < _totalSteps - 1 ? AppSpacing.xs : 0,
                          ),
                          decoration: BoxDecoration(
                            color: index <= _currentStep
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Step ${_currentStep + 1} of $_totalSteps',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _buildStepContent(),
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      flex: 1,
                      child: SButton.ghost(
                        onPressed: _previousStep,
                        label: 'Back',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    flex: 2,
                    child: SButton.primary(
                      onPressed: _nextStep,
                      label: _currentStep == _totalSteps - 1
                          ? 'Get Started'
                          : 'Continue',
                      isFullWidth: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildWorkspaceStep();
      case 2:
        return _buildLeavePolicyStep();
      case 3:
        return _buildEmployeeStep();
      case 4:
        return _buildOpeningBalanceStep();
      case 5:
        return _buildCompletionStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWelcomeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.rocket_launch,
            size: 60,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Welcome to Staffly!',
          style: AppTypography.h1,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Let\'s set up your workspace in just a few steps. This will only take 2-3 minutes.',
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        _buildInfoItem(Icons.check_circle, 'Create your workspace'),
        _buildInfoItem(Icons.check_circle, 'Set up leave policies'),
        _buildInfoItem(Icons.check_circle, 'Add your first employee'),
        _buildInfoItem(Icons.check_circle, 'Start managing HR'),
      ],
    );
  }

  Widget _buildWorkspaceStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Create your workspace', style: AppTypography.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'This is where you\'ll manage your team\'s HR',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        SInput(
          controller: _workspaceNameController,
          label: 'Workspace Name',
          hint: 'Acme Corporation',
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Workspace name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.md),
        SInput(
          controller: _companyNameController,
          label: 'Company Name (Optional)',
          hint: 'Acme Corporation Sdn Bhd',
          helperText: 'Official name for documents',
        ),
      ],
    );
  }

  Widget _buildLeavePolicyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Set up leave policy', style: AppTypography.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'You can customize this later in settings',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Leave Type', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _buildLeaveTypeChip('Annual Leave', 'annual'),
            _buildLeaveTypeChip('Sick Leave', 'sick'),
            _buildLeaveTypeChip('Both', 'both'),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SInput(
          controller: _annualLeaveDaysController,
          label: 'Annual Leave Days',
          hint: '14',
          keyboardType: TextInputType.number,
          helperText: 'Days per year',
        ),
      ],
    );
  }

  Widget _buildLeaveTypeChip(String label, String value) {
    final isSelected = _selectedLeaveType == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedLeaveType = selected ? value : null;
        });
      },
      selectedColor: AppColors.primary.withOpacity(0.1),
      backgroundColor: AppColors.backgroundSecondary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildEmployeeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add your first employee', style: AppTypography.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'You can add more employees later',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: SInput(
                controller: _employeeFirstNameController,
                label: 'First Name',
                hint: 'John',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SInput(
                controller: _employeeLastNameController,
                label: 'Last Name',
                hint: 'Doe',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SInput.email(
          controller: _employeeEmailController,
          label: 'Email',
          hint: 'john@company.com',
        ),
      ],
    );
  }

  Widget _buildOpeningBalanceStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Set opening balance', style: AppTypography.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Starting leave balance for this employee',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        SInput(
          controller: _openingBalanceController,
          label: 'Opening Balance',
          hint: '0',
          keyboardType: TextInputType.number,
          helperText: 'Days available for use immediately',
        ),
        const SizedBox(height: AppSpacing.lg),
        SCard(
          backgroundColor: AppColors.backgroundSecondary,
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'The employee will see this balance immediately. Annual accrual will add more days on Jan 1.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle,
            size: 60,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'You\'re all set!',
          style: AppTypography.h1,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Your workspace is ready. You can now start managing your team\'s HR.',
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        SCard(
          child: Column(
            children: [
              _buildSummaryItem('Workspace', _workspaceNameController.text),
              const Divider(),
              _buildSummaryItem(
                'Leave Policy',
                'Annual Leave (${_annualLeaveDaysController.text} days)',
              ),
              const Divider(),
              _buildSummaryItem(
                'Employee',
                '${_employeeFirstNameController.text} ${_employeeLastNameController.text}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: AppColors.success, size: 20),
          const SizedBox(width: AppSpacing.md),
          Text(text, style: AppTypography.body),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value.isEmpty ? '-' : value,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
