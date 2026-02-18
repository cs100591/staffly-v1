/// Leave Request entity
class LeaveRequest {
  final String id;
  final String employeeId;
  final String policyId;
  final DateTime startDate;
  final DateTime endDate;
  final double daysRequested;
  final bool isHalfDay;
  final String? halfDayType; // 'morning' or 'afternoon'
  final String? reason;
  final String? attachmentUrl;
  final String status;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final Map<String, dynamic>? balanceSnapshot;
  final DateTime createdAt;
  final DateTime updatedAt;

  LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.policyId,
    required this.startDate,
    required this.endDate,
    required this.daysRequested,
    this.isHalfDay = false,
    this.halfDayType,
    this.reason,
    this.attachmentUrl,
    this.status = 'pending',
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.balanceSnapshot,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      policyId: json['policy_id'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      daysRequested: (json['days_requested'] as num).toDouble(),
      isHalfDay: json['is_half_day'] as bool? ?? false,
      halfDayType: json['half_day_type'] as String?,
      reason: json['reason'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
      status: json['status'] as String? ?? 'pending',
      approvedBy: json['approved_by'] as String?,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      rejectionReason: json['rejection_reason'] as String?,
      balanceSnapshot: json['balance_snapshot'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'policy_id': policyId,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'days_requested': daysRequested,
      'is_half_day': isHalfDay,
      'half_day_type': halfDayType,
      'reason': reason,
      'attachment_url': attachmentUrl,
      'status': status,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'balance_snapshot': balanceSnapshot,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  LeaveRequest copyWith({
    String? id,
    String? employeeId,
    String? policyId,
    DateTime? startDate,
    DateTime? endDate,
    double? daysRequested,
    bool? isHalfDay,
    String? halfDayType,
    String? reason,
    String? attachmentUrl,
    String? status,
    String? approvedBy,
    DateTime? approvedAt,
    String? rejectionReason,
    Map<String, dynamic>? balanceSnapshot,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LeaveRequest(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      policyId: policyId ?? this.policyId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      daysRequested: daysRequested ?? this.daysRequested,
      isHalfDay: isHalfDay ?? this.isHalfDay,
      halfDayType: halfDayType ?? this.halfDayType,
      reason: reason ?? this.reason,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      balanceSnapshot: balanceSnapshot ?? this.balanceSnapshot,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
