import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/billing/data/models/billing_model.dart';

/// Billing Service - Handles Stripe integration and subscription management
///
/// Note: This is a simplified implementation. In production, you would:
/// 1. Use flutter_stripe package for payment UI
/// 2. Create Stripe Checkout sessions via Supabase Edge Functions
/// 3. Handle webhooks for subscription events
/// 4. Implement proper error handling and retries
class BillingService {
  final SupabaseService _supabaseService;

  BillingService(this._supabaseService);

  /// Get current billing info for workspace
  Future<Billing?> getBilling(String workspaceId) async {
    try {
      final response = await _supabaseService.client
          .from('billing')
          .select()
          .eq('workspace_id', workspaceId)
          .maybeSingle();

      if (response == null) return null;
      return Billing.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get billing info: $e');
    }
  }

  /// Check if workspace can add more employees
  Future<bool> canAddEmployee({
    required String workspaceId,
    required int currentEmployeeCount,
  }) async {
    try {
      final billing = await getBilling(workspaceId);
      final plan = SubscriptionPlan.defaultPlans.firstWhere(
        (p) => p.id == (billing?.plan ?? 'free'),
        orElse: () => SubscriptionPlan.defaultPlans.first,
      );

      return currentEmployeeCount < plan.maxEmployees;
    } catch (e) {
      return false;
    }
  }

  /// Get remaining employee slots
  Future<int> getRemainingEmployeeSlots({
    required String workspaceId,
    required int currentEmployeeCount,
  }) async {
    try {
      final billing = await getBilling(workspaceId);
      final plan = SubscriptionPlan.defaultPlans.firstWhere(
        (p) => p.id == (billing?.plan ?? 'free'),
        orElse: () => SubscriptionPlan.defaultPlans.first,
      );

      return plan.maxEmployees - currentEmployeeCount;
    } catch (e) {
      return 0;
    }
  }

  /// Check feature availability
  bool isFeatureAvailable({required String plan, required String feature}) {
    final planFeatures = {
      'free': ['basic_leave', 'attendance', 'email_support'],
      'starter': [
        'basic_leave',
        'attendance',
        'expense',
        'basic_reporting',
        'priority_support',
      ],
      'pro': [
        'basic_leave',
        'attendance',
        'expense',
        'advanced_reporting',
        'api_access',
        'dedicated_support',
      ],
    };

    final features = planFeatures[plan] ?? planFeatures['free']!;
    return features.contains(feature);
  }

  /// Get current plan details
  SubscriptionPlan getCurrentPlan(String planId) {
    return SubscriptionPlan.defaultPlans.firstWhere(
      (p) => p.id == planId,
      orElse: () => SubscriptionPlan.defaultPlans.first,
    );
  }

  /// Upgrade plan (initiates Stripe Checkout)
  ///
  /// In production, this would:
  /// 1. Call Supabase Edge Function
  /// 2. Create Stripe Checkout session
  /// 3. Return checkout URL
  /// 4. Handle success/cancel redirects
  Future<String> upgradePlan({
    required String workspaceId,
    required String newPlanId,
    required String successUrl,
    required String cancelUrl,
  }) async {
    try {
      // TODO: Implement Stripe Checkout via Edge Function
      // For now, return a placeholder
      return 'https://checkout.stripe.com/pay/placeholder';
    } catch (e) {
      throw Exception('Failed to initiate upgrade: $e');
    }
  }

  /// Cancel subscription
  Future<void> cancelSubscription(String workspaceId) async {
    try {
      // TODO: Implement via Edge Function
      // This would cancel at period end
    } catch (e) {
      throw Exception('Failed to cancel subscription: $e');
    }
  }

  /// Handle Stripe webhook (called by Edge Function)
  Future<void> handleWebhook(Map<String, dynamic> event) async {
    final eventType = event['type'] as String;

    switch (eventType) {
      case 'customer.subscription.created':
      case 'customer.subscription.updated':
        await _handleSubscriptionUpdate(event['data']['object']);
        break;
      case 'customer.subscription.deleted':
        await _handleSubscriptionDeleted(event['data']['object']);
        break;
      case 'invoice.payment_failed':
        await _handlePaymentFailed(event['data']['object']);
        break;
    }
  }

  Future<void> _handleSubscriptionUpdate(
    Map<String, dynamic> subscription,
  ) async {
    // Update billing info in database
    // TODO: Implement
  }

  Future<void> _handleSubscriptionDeleted(
    Map<String, dynamic> subscription,
  ) async {
    // Mark subscription as cancelled
    // TODO: Implement
  }

  Future<void> _handlePaymentFailed(Map<String, dynamic> invoice) async {
    // Mark workspace as past due
    // TODO: Implement
  }
}
