import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/attendance/data/models/attendance_record_model.dart';
import 'package:staffly_v1/modules/attendance/data/repositories/attendance_repository.dart';
import 'package:staffly_v1/modules/attendance/domain/services/attendance_calculator.dart';
import 'package:staffly_v1/modules/auth/presentation/providers/auth_provider.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  bool _isLoading = false;
  AttendanceRecord? _todayRecord;

  @override
  void initState() {
    super.initState();
    _loadTodayAttendance();
  }

  Future<void> _loadTodayAttendance() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    // TODO: Get employee ID from user
    // For now, this would fetch from repository
  }

  Future<void> _checkIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement actual check-in
      // final repository = ref.read(attendanceRepositoryProvider);
      // await repository.checkIn(
      //   employeeId: employeeId,
      //   timestamp: DateTime.now(),
      // );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checked in successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to check in: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _checkOut() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement actual check-out
      // Calculate working hours
      // final workingHours = AttendanceCalculator.calculateWorkingHours(...);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checked out successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to check out: $e'),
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
    final now = DateTime.now();
    final isWeekend = AttendanceCalculator.isWeekend(now);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date display
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(now),
              style: AppTypography.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),

            // Weekend warning
            if (isWeekend) ...[
              SCard(
                backgroundColor: AppColors.warningLight,
                child: Row(
                  children: [
                    const Icon(Icons.weekend, color: AppColors.warning),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'It\'s the weekend! You can still record attendance if you\'re working.',
                        style: AppTypography.body.copyWith(
                          color: AppColors.warningDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Main action card
            SCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  // Status icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _todayRecord?.checkIn != null
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _todayRecord?.checkIn != null
                          ? Icons.check_circle
                          : Icons.touch_app,
                      size: 40,
                      color: _todayRecord?.checkIn != null
                          ? AppColors.success
                          : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Status text
                  Text(
                    _todayRecord?.checkIn != null
                        ? (_todayRecord?.checkOut != null
                              ? 'Checked Out'
                              : 'Checked In')
                        : 'Not Checked In',
                    style: AppTypography.h2,
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // Time display
                  if (_todayRecord?.checkIn != null) ...[
                    Text(
                      'Check-in: ${DateFormat('HH:mm').format(_todayRecord!.checkIn!)}',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (_todayRecord?.checkOut != null) ...[
                    Text(
                      'Check-out: ${DateFormat('HH:mm').format(_todayRecord!.checkOut!)}',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Working hours: ${AttendanceCalculator.formatDuration(_todayRecord?.workingHours ?? 0)}',
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),

                  // Action button
                  if (_todayRecord?.checkOut == null) ...[
                    _todayRecord?.checkIn == null
                        ? SButton.primary(
                            onPressed: _isLoading ? null : _checkIn,
                            label: 'Check In',
                            isLoading: _isLoading,
                            isFullWidth: true,
                            size: SButtonSize.large,
                          )
                        : SButton.secondary(
                            onPressed: _isLoading ? null : _checkOut,
                            label: 'Check Out',
                            isLoading: _isLoading,
                            isFullWidth: true,
                            size: SButtonSize.large,
                          ),
                  ] else ...[
                    SCard(
                      backgroundColor: AppColors.successLight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Attendance recorded for today',
                            style: AppTypography.body.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Quick stats
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    label: 'This Week',
                    value: '0 hrs',
                    icon: Icons.calendar_view_week,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _buildStatCard(
                    label: 'This Month',
                    value: '0 hrs',
                    icon: Icons.calendar_month,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Recent attendance
            Text('Recent Attendance', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildRecentAttendanceList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return SCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.h3),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAttendanceList() {
    // TODO: Fetch recent attendance from repository
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Text('No recent attendance records', style: AppTypography.body),
      ),
    );
  }
}
