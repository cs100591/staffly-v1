import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:staffly_v1/config/constants.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/leave/data/models/leave_policy_model.dart';
import 'package:staffly_v1/modules/leave/domain/services/leave_calculator.dart';
import 'package:staffly_v1/modules/workspace/presentation/providers/workspace_provider.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class LeaveApplicationPage extends ConsumerStatefulWidget {
  const LeaveApplicationPage({super.key});

  @override
  ConsumerState<LeaveApplicationPage> createState() =>
      _LeaveApplicationPageState();
}

class _LeaveApplicationPageState extends ConsumerState<LeaveApplicationPage> {
  final _formKey = GlobalKey<FormState>();

  LeavePolicy? _selectedPolicy;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isHalfDay = false;
  String? _halfDayType; // 'morning' or 'afternoon'
  final _reasonController = TextEditingController();

  double _calculatedDays = 0;
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _calculateDays() {
    if (_startDate == null || _endDate == null) return;

    setState(() {
      _calculatedDays = LeaveCalculator.calculateLeaveDays(
        startDate: _startDate!,
        endDate: _endDate!,
        isHalfDay: _isHalfDay,
        halfDayType: _halfDayType,
      );
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final initialDate = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? (_startDate ?? DateTime.now()));

    final firstDate = DateTime.now().subtract(const Duration(days: 365));
    final lastDate = DateTime.now().add(const Duration(days: 365));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          // Reset end date if it's before start date
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
        _calculateDays();
      });
    }
  }

  Future<void> _submitApplication() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedPolicy == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a leave type'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select start and end dates'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Submit to repository
      // await ref.read(leaveRequestProvider.notifier).submit(
      //   policyId: _selectedPolicy!.id,
      //   startDate: _startDate!,
      //   endDate: _endDate!,
      //   daysRequested: _calculatedDays,
      //   isHalfDay: _isHalfDay,
      //   halfDayType: _halfDayType,
      //   reason: _reasonController.text,
      // );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Leave application submitted successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      // Navigate back
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apply for Leave')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Leave Type Selection
              _buildLeaveTypeSelector(),
              const SizedBox(height: AppSpacing.lg),

              // Half Day Toggle
              SCard(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Half Day Leave',
                        style: AppTypography.bodyLarge,
                      ),
                    ),
                    Switch(
                      value: _isHalfDay,
                      onChanged: (value) {
                        setState(() {
                          _isHalfDay = value;
                          if (_isHalfDay) {
                            // For half day, start and end are same
                            if (_startDate != null) {
                              _endDate = _startDate;
                            }
                            _halfDayType = 'morning';
                          } else {
                            _halfDayType = null;
                          }
                          _calculateDays();
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Half Day Type (if half day)
              if (_isHalfDay) ...[
                Row(
                  children: [
                    Expanded(
                      child: _buildHalfDayOption(
                        label: 'Morning',
                        value: 'morning',
                        icon: Icons.wb_sunny_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildHalfDayOption(
                        label: 'Afternoon',
                        value: 'afternoon',
                        icon: Icons.wb_twilight_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Date Selection
              _buildDateSelection(),
              const SizedBox(height: AppSpacing.lg),

              // Calculated Days
              if (_calculatedDays > 0) ...[
                SCard(
                  backgroundColor: AppColors.primary.withOpacity(0.05),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Days Requested',
                        style: AppTypography.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${_calculatedDays.toStringAsFixed(1)} day${_calculatedDays != 1 ? 's' : ''}',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Reason
              SInput.multiline(
                controller: _reasonController,
                label: 'Reason (Optional)',
                hint: 'Enter reason for leave...',
                maxLines: 4,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Info Card
              SCard(
                backgroundColor: AppColors.backgroundSecondary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Important Notes',
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildInfoItem('Weekends are automatically excluded'),
                    _buildInfoItem('Public holidays are not yet deducted'),
                    _buildInfoItem('Half day = 0.5 days'),
                    _buildInfoItem('Your manager will be notified'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Submit Button
              SButton.primary(
                onPressed: _isLoading ? null : _submitApplication,
                label: 'Submit Application',
                isLoading: _isLoading,
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveTypeSelector() {
    // TODO: Fetch from provider
    final policies = [
      LeavePolicy(
        id: '1',
        workspaceId: '1',
        name: 'Annual Leave',
        leaveType: 'annual',
        daysPerYear: 14,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      LeavePolicy(
        id: '2',
        workspaceId: '1',
        name: 'Sick Leave',
        leaveType: 'sick',
        daysPerYear: 14,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Leave Type', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        ...policies.map((policy) => _buildPolicyOption(policy)),
      ],
    );
  }

  Widget _buildPolicyOption(LeavePolicy policy) {
    final isSelected = _selectedPolicy?.id == policy.id;

    return SCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      border: isSelected
          ? Border.all(color: AppColors.primary, width: 2)
          : null,
      onTap: () {
        setState(() {
          _selectedPolicy = policy;
        });
      },
      child: Row(
        children: [
          Radio<LeavePolicy>(
            value: policy,
            groupValue: _selectedPolicy,
            onChanged: (value) {
              setState(() {
                _selectedPolicy = value;
              });
            },
            activeColor: AppColors.primary,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  policy.name,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${policy.daysPerYear.toStringAsFixed(0)} days per year',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHalfDayOption({
    required String label,
    required String value,
    required IconData icon,
  }) {
    final isSelected = _halfDayType == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _halfDayType = value;
          _calculateDays();
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : AppColors.backgroundSecondary,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.body.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_isHalfDay ? 'Date' : 'Date Range', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: _buildDatePicker(
                label: 'Start Date',
                date: _startDate,
                onTap: () => _selectDate(context, true),
              ),
            ),
            if (!_isHalfDay) ...[
              const SizedBox(width: AppSpacing.md),
              const Icon(Icons.arrow_forward, color: AppColors.textMuted),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _buildDatePicker(
                  label: 'End Date',
                  date: _endDate,
                  onTap: () => _selectDate(context, false),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppBorderRadius.input),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: date != null ? AppColors.primary : AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  date != null
                      ? DateFormat('dd MMM yyyy').format(date)
                      : 'Select',
                  style: AppTypography.body.copyWith(
                    color: date != null
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                    fontWeight: date != null
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              color: AppColors.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
