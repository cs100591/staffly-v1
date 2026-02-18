/// Attendance Record entity
class AttendanceRecord {
  final String id;
  final String employeeId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final double? workingHours;
  final double? overtimeHours;
  final String status;
  final Map<String, dynamic>? checkInLocation;
  final Map<String, dynamic>? checkOutLocation;
  final String? notes;
  final bool isManualEntry;
  final DateTime createdAt;
  final DateTime updatedAt;

  AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.workingHours,
    this.overtimeHours,
    this.status = 'present',
    this.checkInLocation,
    this.checkOutLocation,
    this.notes,
    this.isManualEntry = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      date: DateTime.parse(json['date'] as String),
      checkIn: json['check_in'] != null
          ? DateTime.parse(json['check_in'] as String)
          : null,
      checkOut: json['check_out'] != null
          ? DateTime.parse(json['check_out'] as String)
          : null,
      workingHours: json['working_hours'] != null
          ? (json['working_hours'] as num).toDouble()
          : null,
      overtimeHours: json['overtime_hours'] != null
          ? (json['overtime_hours'] as num).toDouble()
          : null,
      status: json['status'] as String? ?? 'present',
      checkInLocation: json['check_in_location'] as Map<String, dynamic>?,
      checkOutLocation: json['check_out_location'] as Map<String, dynamic>?,
      notes: json['notes'] as String?,
      isManualEntry: json['is_manual_entry'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'date': date.toIso8601String().split('T')[0],
      'check_in': checkIn?.toIso8601String(),
      'check_out': checkOut?.toIso8601String(),
      'working_hours': workingHours,
      'overtime_hours': overtimeHours,
      'status': status,
      'check_in_location': checkInLocation,
      'check_out_location': checkOutLocation,
      'notes': notes,
      'is_manual_entry': isManualEntry,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  AttendanceRecord copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    DateTime? checkIn,
    DateTime? checkOut,
    double? workingHours,
    double? overtimeHours,
    String? status,
    Map<String, dynamic>? checkInLocation,
    Map<String, dynamic>? checkOutLocation,
    String? notes,
    bool? isManualEntry,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      workingHours: workingHours ?? this.workingHours,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      status: status ?? this.status,
      checkInLocation: checkInLocation ?? this.checkInLocation,
      checkOutLocation: checkOutLocation ?? this.checkOutLocation,
      notes: notes ?? this.notes,
      isManualEntry: isManualEntry ?? this.isManualEntry,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Attendance status constants
class AttendanceStatus {
  AttendanceStatus._();

  static const String present = 'present';
  static const String absent = 'absent';
  static const String late = 'late';
  static const String earlyLeave = 'early_leave';
  static const String onLeave = 'on_leave';
  static const String holiday = 'holiday';
  static const String restDay = 'rest_day';

  static const Map<String, String> labels = {
    present: 'Present',
    absent: 'Absent',
    late: 'Late',
    earlyLeave: 'Early Leave',
    onLeave: 'On Leave',
    holiday: 'Holiday',
    restDay: 'Rest Day',
  };

  static const Map<String, int> colors = {
    present: 0xFF2E7D5B, // Muted Green
    absent: 0xFFB94A48, // Muted Red
    late: 0xFFC49A2C, // Soft Amber
    earlyLeave: 0xFFC49A2C, // Soft Amber
    onLeave: 0xFF1E2A38, // Deep Navy
    holiday: 0xFF6B7280, // Gray
    restDay: 0xFF9CA3AF, // Light Gray
  };
}
