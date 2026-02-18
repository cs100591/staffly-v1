import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/billing/data/models/billing_model.dart';
import 'package:staffly_v1/modules/billing/domain/services/billing_service.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';

class BillingPage extends ConsumerWidget {
  const BillingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Billing & Plans')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current plan card
            _buildCurrentPlanCard(),
            const SizedBox(height: AppSpacing.xl),

            // Available plans
            Text('Available Plans', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildPlansList(),
            const SizedBox(height: AppSpacing.xl),

            // Billing history
            Text('Billing History', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.md),
            _buildBillingHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPlanCard() {
    // TODO: Get current plan from provider
    const currentPlanId = 'free';
    final currentPlan = SubscriptionPlan.defaultPlans.firstWhere(
      (p) => p.id == currentPlanId,
    );

    return SCard(
      backgroundColor: AppColors.primary.withOpacity(0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Plan',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppBorderRadius.full),
                ),
                child: Text(
                  currentPlan.name,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textInverse,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            currentPlan.monthlyPrice == 0
                ? 'Free'
                : 'RM ${currentPlan.monthlyPrice.toStringAsFixed(0)}/month',
            style: AppTypography.h2,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Up to ${currentPlan.maxEmployees} employees',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          ...currentPlan.features.map((feature) => _buildFeatureItem(feature)),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: AppColors.success),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(feature, style: AppTypography.bodySmall)),
        ],
      ),
    );
  }

  Widget _buildPlansList() {
    return Column(
      children: SubscriptionPlan.defaultPlans.where((p) => p.id != 'free').map((
        plan,
      ) {
        return _buildPlanCard(plan);
      }).toList(),
    );
  }

  Widget _buildPlanCard(SubscriptionPlan plan) {
    return SCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      border: plan.isPopular
          ? Border.all(color: AppColors.primary, width: 2)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plan.isPopular) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppBorderRadius.md - 2),
                  bottomRight: Radius.circular(AppBorderRadius.md),
                ),
              ),
              child: Text(
                'MOST POPULAR',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textInverse,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(plan.name, style: AppTypography.h3),
              Text(
                'RM ${plan.monthlyPrice.toStringAsFixed(0)}/mo',
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Up to ${plan.maxEmployees} employees',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          ...plan.features.map((feature) => _buildFeatureItem(feature)),
          const SizedBox(height: AppSpacing.md),
          SButton.primary(
            onPressed: () {
              // TODO: Initiate Stripe checkout
            },
            label: 'Upgrade to ${plan.name}',
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildBillingHistory() {
    return SCard(
      backgroundColor: AppColors.backgroundSecondary,
      child: Column(
        children: [
          const Icon(Icons.receipt_long, size: 48, color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No billing history yet',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your invoices will appear here',
            style: AppTypography.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
