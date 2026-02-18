import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/approval/data/models/approval_request_model.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class ApprovalsPage extends ConsumerStatefulWidget {
  const ApprovalsPage({super.key});

  @override
  ConsumerState<ApprovalsPage> createState() => _ApprovalsPageState();
}

class _ApprovalsPageState extends ConsumerState<ApprovalsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approvals'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPendingList(), _buildHistoryList()],
      ),
    );
  }

  Widget _buildPendingList() {
    // TODO: Fetch from provider
    final pendingApprovals = <ApprovalRequest>[];

    if (pendingApprovals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 64,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No pending approvals',
              style: AppTypography.h4.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You\'re all caught up!',
              style: AppTypography.body.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: pendingApprovals.length,
      itemBuilder: (context, index) {
        final approval = pendingApprovals[index];
        return _buildApprovalCard(approval, isPending: true);
      },
    );
  }

  Widget _buildHistoryList() {
    // TODO: Fetch from provider
    final historyApprovals = <ApprovalRequest>[];

    if (historyApprovals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history, size: 64, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No approval history',
              style: AppTypography.h4.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: historyApprovals.length,
      itemBuilder: (context, index) {
        final approval = historyApprovals[index];
        return _buildApprovalCard(approval, isPending: false);
      },
    );
  }

  Widget _buildApprovalCard(
    ApprovalRequest approval, {
    required bool isPending,
  }) {
    final statusColor = Color(
      ApprovalStatus.colors[approval.status] ?? 0xFF6B7280,
    );
    final requestTypeLabel =
        RequestTypes.labels[approval.requestType] ?? approval.requestType;
    final requestTypeIcon =
        RequestTypes.icons[approval.requestType] ?? Icons.help;

    return SCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppBorderRadius.md),
                ),
                child: Icon(requestTypeIcon, color: statusColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      requestTypeLabel,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'From: Employee Name', // TODO: Get employee name
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppBorderRadius.full),
                ),
                child: Text(
                  ApprovalStatus.labels[approval.status] ?? approval.status,
                  style: AppTypography.caption.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: SButton.secondary(
                    onPressed: () => _showRejectDialog(approval),
                    label: 'Reject',
                    size: SButtonSize.small,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SButton.primary(
                    onPressed: () => _approveRequest(approval),
                    label: 'Approve',
                    size: SButtonSize.small,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _approveRequest(ApprovalRequest approval) async {
    // TODO: Implement approval
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Request approved'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _showRejectDialog(ApprovalRequest approval) async {
    final reasonController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: AppSpacing.md),
            SInput.multiline(
              controller: reasonController,
              label: 'Reason',
              hint: 'Enter rejection reason...',
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          SButton.danger(
            onPressed: () {
              // TODO: Implement rejection
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request rejected'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            label: 'Reject',
          ),
        ],
      ),
    );
  }
}
