/// Overtime Request entity
class OvertimeRequest {
  final String id;
  final String employeeId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final double hoursRequested;
  final double? hoursApproved;
  final double rateMultiplier;
  final String reason;
  final String status;
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  OvertimeRequest({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.hoursRequested,
    this.hoursApproved,
    this.rateMultiplier = 1.5,
    required this.reason,
    this.status = 'pending',
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OvertimeRequest.fromJson(Map<String, dynamic> json) {
    return OvertimeRequest(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      hoursRequested: (json['hours_requested'] as num).toDouble(),
      hoursApproved: json['hours_approved'] != null
          ? (json['hours_approved'] as num).toDouble()
          : null,
      rateMultiplier: (json['rate_multiplier'] as num?)?.toDouble() ?? 1.5,
      reason: json['reason'] as String,
      status: json['status'] as String? ?? 'pending',
      approvedBy: json['approved_by'] as String?,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'date': date.toIso8601String().split('T')[0],
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'hours_requested': hoursRequested,
      'hours_approved': hoursApproved,
      'rate_multiplier': rateMultiplier,
      'reason': reason,
      'status': status,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  OvertimeRequest copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    double? hoursRequested,
    double? hoursApproved,
    double? rateMultiplier,
    String? reason,
    String? status,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OvertimeRequest(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hoursRequested: hoursRequested ?? this.hoursRequested,
      hoursApproved: hoursApproved ?? this.hoursApproved,
      rateMultiplier: rateMultiplier ?? this.rateMultiplier,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// OT Rate multipliers (MY/SG standard)
class OTRates {
  OTRates._();

  static const double normal = 1.5; // Weekday OT
  static const double restDay = 2.0; // Rest day OT
  static const double publicHoliday = 3.0; // Public holiday OT

  static final Map<double, String> labels = {
    normal: '1.5x (Weekday)',
    restDay: '2.0x (Rest Day)',
    publicHoliday: '3.0x (Public Holiday)',
  };
}
