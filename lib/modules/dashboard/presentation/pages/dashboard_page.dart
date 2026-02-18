import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';
import 'package:staffly_v1/modules/leave/presentation/pages/leave_application_page.dart';
import 'package:staffly_v1/modules/attendance/presentation/pages/attendance_page.dart';
import 'package:staffly_v1/modules/expense/presentation/pages/expense_submission_page.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Show notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome section
            _buildWelcomeSection(),
            const SizedBox(height: AppSpacing.xl),

            // Today's summary
            Text('Today', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildTodaySummary(),
            const SizedBox(height: AppSpacing.xl),

            // Quick actions
            Text('Quick Actions', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildQuickActions(context),
            const SizedBox(height: AppSpacing.xl),

            // Pending approvals (for managers)
            _buildPendingApprovalsSection(),
            const SizedBox(height: AppSpacing.xl),

            // Upcoming leave
            Text('Upcoming Leave', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildUpcomingLeave(),
            const SizedBox(height: AppSpacing.xl),

            // This month summary
            Text('This Month', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildMonthlySummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    // TODO: Get user name from provider
    const userName = 'John Doe';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good morning,',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        Text(userName, style: AppTypography.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Here\'s what\'s happening today',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTodaySummary() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Checked In',
            value: '--:--',
            icon: Icons.login,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildStatCard(
            label: 'Working Hours',
            value: '0h 0m',
            icon: Icons.access_time,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return SCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTypography.h3),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionButton(
            label: 'Check In',
            icon: Icons.login,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AttendancePage()),
              );
            },
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildQuickActionButton(
            label: 'Apply Leave',
            icon: Icons.beach_access,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LeaveApplicationPage(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildQuickActionButton(
            label: 'Submit Expense',
            icon: Icons.receipt,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ExpenseSubmissionPage(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingApprovalsSection() {
    // TODO: Check if user is manager/admin
    const isManager = true;

    if (!isManager) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Pending Approvals', style: AppTypography.h4),
            TextButton(
              onPressed: () {
                // TODO: Navigate to approvals page
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _buildPendingApprovalsList(),
      ],
    );
  }

  Widget _buildPendingApprovalsList() {
    // TODO: Fetch from provider
    final pendingCount = 0;

    if (pendingCount == 0) {
      return SCard(
        backgroundColor: AppColors.backgroundSecondary,
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'No pending approvals. You\'re all caught up!',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // TODO: Show pending approval items
      ],
    );
  }

  Widget _buildUpcomingLeave() {
    // TODO: Fetch from provider
    final upcomingLeave = <Map<String, dynamic>>[];

    if (upcomingLeave.isEmpty) {
      return SCard(
        backgroundColor: AppColors.backgroundSecondary,
        child: Row(
          children: [
            const Icon(Icons.beach_access, color: AppColors.textMuted),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'No upcoming leave in the next 30 days',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: upcomingLeave.map((leave) {
        return SCard(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leave['name'] ?? 'Leave',
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${leave['days']} days • Starting ${leave['startDate']}',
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
      }).toList(),
    );
  }

  Widget _buildMonthlySummary() {
    return Row(
      children: [
        Expanded(
          child: _buildMonthlyStatCard(
            label: 'Leave Taken',
            value: '0',
            unit: 'days',
            icon: Icons.beach_access,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildMonthlyStatCard(
            label: 'OT Hours',
            value: '0',
            unit: 'hrs',
            icon: Icons.access_time,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyStatCard({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
  }) {
    return SCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(text: value),
                      TextSpan(
                        text: ' $unit',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
