/// Leave Transaction entity - audit trail for all leave balance changes
class LeaveTransaction {
  final String id;
  final String employeeId;
  final String policyId;
  final String? requestId;
  final String transactionType;
  final double days;
  final double balanceBefore;
  final double balanceAfter;
  final String? notes;
  final DateTime createdAt;
  final String? createdBy;

  LeaveTransaction({
    required this.id,
    required this.employeeId,
    required this.policyId,
    this.requestId,
    required this.transactionType,
    required this.days,
    required this.balanceBefore,
    required this.balanceAfter,
    this.notes,
    required this.createdAt,
    this.createdBy,
  });

  factory LeaveTransaction.fromJson(Map<String, dynamic> json) {
    return LeaveTransaction(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      policyId: json['policy_id'] as String,
      requestId: json['request_id'] as String?,
      transactionType: json['transaction_type'] as String,
      days: (json['days'] as num).toDouble(),
      balanceBefore: (json['balance_before'] as num).toDouble(),
      balanceAfter: (json['balance_after'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      createdBy: json['created_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'policy_id': policyId,
      'request_id': requestId,
      'transaction_type': transactionType,
      'days': days,
      'balance_before': balanceBefore,
      'balance_after': balanceAfter,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'created_by': createdBy,
    };
  }

  LeaveTransaction copyWith({
    String? id,
    String? employeeId,
    String? policyId,
    String? requestId,
    String? transactionType,
    double? days,
    double? balanceBefore,
    double? balanceAfter,
    String? notes,
    DateTime? createdAt,
    String? createdBy,
  }) {
    return LeaveTransaction(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      policyId: policyId ?? this.policyId,
      requestId: requestId ?? this.requestId,
      transactionType: transactionType ?? this.transactionType,
      days: days ?? this.days,
      balanceBefore: balanceBefore ?? this.balanceBefore,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}

/// Transaction type constants
class TransactionTypes {
  TransactionTypes._();

  static const String accrual = 'accrual';
  static const String usage = 'usage';
  static const String adjustment = 'adjustment';
  static const String carryForward = 'carry_forward';
  static const String reset = 'reset';
  static const String expired = 'expired';

  static const Map<String, String> labels = {
    accrual: 'Accrual',
    usage: 'Usage',
    adjustment: 'Adjustment',
    carryForward: 'Carry Forward',
    reset: 'Yearly Reset',
    expired: 'Expired',
  };

  static const Map<String, String> descriptions = {
    accrual: 'Days added through monthly/yearly accrual',
    usage: 'Days used for leave requests',
    adjustment: 'Manual adjustment by admin',
    carryForward: 'Days carried forward from previous year',
    reset: 'Yearly balance reset',
    expired: 'Carry forward days expired',
  };
}
