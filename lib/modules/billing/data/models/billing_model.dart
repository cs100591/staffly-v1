/// Subscription Plan entity
class SubscriptionPlan {
  final String id;
  final String name;
  final String stripePriceId;
  final int maxEmployees;
  final double monthlyPrice;
  final String currency;
  final List<String> features;
  final bool isPopular;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.stripePriceId,
    required this.maxEmployees,
    required this.monthlyPrice,
    this.currency = 'MYR',
    required this.features,
    this.isPopular = false,
  });

  static List<SubscriptionPlan> get defaultPlans => [
    SubscriptionPlan(
      id: 'free',
      name: 'Free',
      stripePriceId: '',
      maxEmployees: 5,
      monthlyPrice: 0,
      features: [
        'Up to 5 employees',
        'Basic leave management',
        'Attendance tracking',
        'Email support',
      ],
    ),
    SubscriptionPlan(
      id: 'starter',
      name: 'Starter',
      stripePriceId: 'price_starter', // Replace with actual Stripe price ID
      maxEmployees: 25,
      monthlyPrice: 49,
      features: [
        'Up to 25 employees',
        'All Free features',
        'Expense claims',
        'Basic reporting',
        'Priority support',
      ],
    ),
    SubscriptionPlan(
      id: 'pro',
      name: 'Pro',
      stripePriceId: 'price_pro', // Replace with actual Stripe price ID
      maxEmployees: 100,
      monthlyPrice: 149,
      isPopular: true,
      features: [
        'Up to 100 employees',
        'All Starter features',
        'Advanced reporting',
        'API access',
        'Dedicated support',
      ],
    ),
  ];
}

/// Billing entity
class Billing {
  final String workspaceId;
  final String plan;
  final String status;
  final String? stripeCustomerId;
  final String? stripeSubscriptionId;
  final DateTime? currentPeriodStart;
  final DateTime? currentPeriodEnd;
  final DateTime? trialEnd;
  final DateTime createdAt;
  final DateTime updatedAt;

  Billing({
    required this.workspaceId,
    this.plan = 'free',
    this.status = 'active',
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    this.currentPeriodStart,
    this.currentPeriodEnd,
    this.trialEnd,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Billing.fromJson(Map<String, dynamic> json) {
    return Billing(
      workspaceId: json['workspace_id'] as String,
      plan: json['plan'] as String? ?? 'free',
      status: json['status'] as String? ?? 'active',
      stripeCustomerId: json['stripe_customer_id'] as String?,
      stripeSubscriptionId: json['stripe_subscription_id'] as String?,
      currentPeriodStart: json['current_period_start'] != null
          ? DateTime.parse(json['current_period_start'] as String)
          : null,
      currentPeriodEnd: json['current_period_end'] != null
          ? DateTime.parse(json['current_period_end'] as String)
          : null,
      trialEnd: json['trial_end'] != null
          ? DateTime.parse(json['trial_end'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workspace_id': workspaceId,
      'plan': plan,
      'status': status,
      'stripe_customer_id': stripeCustomerId,
      'stripe_subscription_id': stripeSubscriptionId,
      'current_period_start': currentPeriodStart?.toIso8601String(),
      'current_period_end': currentPeriodEnd?.toIso8601String(),
      'trial_end': trialEnd?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isActive => status == 'active';
  bool get isTrialing => status == 'trialing';
  bool get isPastDue => status == 'past_due';
  bool get isCancelled => status == 'cancelled';
}
