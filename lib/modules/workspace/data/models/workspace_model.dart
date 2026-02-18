/// Workspace entity (simplified - without freezed for now)
class Workspace {
  final String id;
  final String name;
  final String slug;
  final String? companyName;
  final String? companyLogoUrl;
  final String timezone;
  final String countryCode;
  final String currency;
  final String plan;
  final int maxEmployees;
  final String? stripeCustomerId;
  final String? stripeSubscriptionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Workspace({
    required this.id,
    required this.name,
    required this.slug,
    this.companyName,
    this.companyLogoUrl,
    this.timezone = 'Asia/Kuala_Lumpur',
    this.countryCode = 'MY',
    this.currency = 'MYR',
    this.plan = 'free',
    this.maxEmployees = 5,
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create from Supabase JSON
  factory Workspace.fromJson(Map<String, dynamic> json) {
    return Workspace(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      companyName: json['company_name'] as String?,
      companyLogoUrl: json['company_logo_url'] as String?,
      timezone: json['timezone'] as String? ?? 'Asia/Kuala_Lumpur',
      countryCode: json['country_code'] as String? ?? 'MY',
      currency: json['currency'] as String? ?? 'MYR',
      plan: json['plan'] as String? ?? 'free',
      maxEmployees: json['max_employees'] as int? ?? 5,
      stripeCustomerId: json['stripe_customer_id'] as String?,
      stripeSubscriptionId: json['stripe_subscription_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Convert to Supabase JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'company_name': companyName,
      'company_logo_url': companyLogoUrl,
      'timezone': timezone,
      'country_code': countryCode,
      'currency': currency,
      'plan': plan,
      'max_employees': maxEmployees,
      'stripe_customer_id': stripeCustomerId,
      'stripe_subscription_id': stripeSubscriptionId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create empty workspace (for forms)
  factory Workspace.empty() => Workspace(
    id: '',
    name: '',
    slug: '',
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  /// Get full company name or workspace name
  String get displayName => companyName ?? name;

  /// Copy with method
  Workspace copyWith({
    String? id,
    String? name,
    String? slug,
    String? companyName,
    String? companyLogoUrl,
    String? timezone,
    String? countryCode,
    String? currency,
    String? plan,
    int? maxEmployees,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Workspace(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      companyName: companyName ?? this.companyName,
      companyLogoUrl: companyLogoUrl ?? this.companyLogoUrl,
      timezone: timezone ?? this.timezone,
      countryCode: countryCode ?? this.countryCode,
      currency: currency ?? this.currency,
      plan: plan ?? this.plan,
      maxEmployees: maxEmployees ?? this.maxEmployees,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
      stripeSubscriptionId: stripeSubscriptionId ?? this.stripeSubscriptionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
