/// Leave Policy entity - defines leave rules for a workspace
class LeavePolicy {
  final String id;
  final String workspaceId;
  final String name;
  final String leaveType;
  final double daysPerYear;
  final String accrualMethod;
  final bool carryForwardEnabled;
  final double? carryForwardMaxDays;
  final int? carryForwardExpiryMonths;
  final bool halfDayAllowed;
  final int minNoticeDays;
  final int? maxConsecutiveDays;
  final bool requiresAttachment;
  final DateTime createdAt;
  final DateTime updatedAt;

  LeavePolicy({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.leaveType,
    required this.daysPerYear,
    this.accrualMethod = 'annual',
    this.carryForwardEnabled = false,
    this.carryForwardMaxDays,
    this.carryForwardExpiryMonths,
    this.halfDayAllowed = true,
    this.minNoticeDays = 1,
    this.maxConsecutiveDays,
    this.requiresAttachment = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LeavePolicy.fromJson(Map<String, dynamic> json) {
    return LeavePolicy(
      id: json['id'] as String,
      workspaceId: json['workspace_id'] as String,
      name: json['name'] as String,
      leaveType: json['leave_type'] as String,
      daysPerYear: (json['days_per_year'] as num).toDouble(),
      accrualMethod: json['accrual_method'] as String? ?? 'annual',
      carryForwardEnabled: json['carry_forward_enabled'] as bool? ?? false,
      carryForwardMaxDays: json['carry_forward_max_days'] != null
          ? (json['carry_forward_max_days'] as num).toDouble()
          : null,
      carryForwardExpiryMonths: json['carry_forward_expiry_months'] as int?,
      halfDayAllowed: json['half_day_allowed'] as bool? ?? true,
      minNoticeDays: json['min_notice_days'] as int? ?? 1,
      maxConsecutiveDays: json['max_consecutive_days'] as int?,
      requiresAttachment: json['requires_attachment'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'name': name,
      'leave_type': leaveType,
      'days_per_year': daysPerYear,
      'accrual_method': accrualMethod,
      'carry_forward_enabled': carryForwardEnabled,
      'carry_forward_max_days': carryForwardMaxDays,
      'carry_forward_expiry_months': carryForwardExpiryMonths,
      'half_day_allowed': halfDayAllowed,
      'min_notice_days': minNoticeDays,
      'max_consecutive_days': maxConsecutiveDays,
      'requires_attachment': requiresAttachment,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  LeavePolicy copyWith({
    String? id,
    String? workspaceId,
    String? name,
    String? leaveType,
    double? daysPerYear,
    String? accrualMethod,
    bool? carryForwardEnabled,
    double? carryForwardMaxDays,
    int? carryForwardExpiryMonths,
    bool? halfDayAllowed,
    int? minNoticeDays,
    int? maxConsecutiveDays,
    bool? requiresAttachment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LeavePolicy(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      leaveType: leaveType ?? this.leaveType,
      daysPerYear: daysPerYear ?? this.daysPerYear,
      accrualMethod: accrualMethod ?? this.accrualMethod,
      carryForwardEnabled: carryForwardEnabled ?? this.carryForwardEnabled,
      carryForwardMaxDays: carryForwardMaxDays ?? this.carryForwardMaxDays,
      carryForwardExpiryMonths:
          carryForwardExpiryMonths ?? this.carryForwardExpiryMonths,
      halfDayAllowed: halfDayAllowed ?? this.halfDayAllowed,
      minNoticeDays: minNoticeDays ?? this.minNoticeDays,
      maxConsecutiveDays: maxConsecutiveDays ?? this.maxConsecutiveDays,
      requiresAttachment: requiresAttachment ?? this.requiresAttachment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
