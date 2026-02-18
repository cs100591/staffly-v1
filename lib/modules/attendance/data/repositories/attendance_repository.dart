import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/attendance/data/models/attendance_record_model.dart';

/// Attendance Repository
class AttendanceRepository {
  final SupabaseService _supabaseService;

  AttendanceRepository(this._supabaseService);

  /// Get attendance record for date
  Future<AttendanceRecord?> getRecordForDate({
    required String employeeId,
    required DateTime date,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await _supabaseService.client
          .from('attendance_records')
          .select()
          .eq('employee_id', employeeId)
          .eq('date', dateStr)
          .maybeSingle();

      if (response == null) return null;
      return AttendanceRecord.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get attendance record: $e');
    }
  }

  /// Get attendance records for date range
  Future<List<AttendanceRecord>> getRecordsForRange({
    required String employeeId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final startStr = startDate.toIso8601String().split('T')[0];
      final endStr = endDate.toIso8601String().split('T')[0];

      final response = await _supabaseService.client
          .from('attendance_records')
          .select()
          .eq('employee_id', employeeId)
          .gte('date', startStr)
          .lte('date', endStr)
          .order('date');

      return (response as List)
          .map((json) => AttendanceRecord.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get attendance records: $e');
    }
  }

  /// Check in
  Future<AttendanceRecord> checkIn({
    required String employeeId,
    required DateTime timestamp,
    Map<String, dynamic>? location,
  }) async {
    try {
      final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
      final dateStr = date.toIso8601String().split('T')[0];

      // Check if record exists
      final existing = await getRecordForDate(
        employeeId: employeeId,
        date: date,
      );

      if (existing != null) {
        // Update existing record
        final response = await _supabaseService.client
            .from('attendance_records')
            .update({
              'check_in': timestamp.toIso8601String(),
              'check_in_location': location,
              'status': 'present',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', existing.id)
            .select()
            .single();

        return AttendanceRecord.fromJson(response);
      } else {
        // Create new record
        final response = await _supabaseService.client
            .from('attendance_records')
            .insert({
              'employee_id': employeeId,
              'date': dateStr,
              'check_in': timestamp.toIso8601String(),
              'check_in_location': location,
              'status': 'present',
            })
            .select()
            .single();

        return AttendanceRecord.fromJson(response);
      }
    } catch (e) {
      throw Exception('Failed to check in: $e');
    }
  }

  /// Check out
  Future<AttendanceRecord> checkOut({
    required String employeeId,
    required DateTime timestamp,
    Map<String, dynamic>? location,
    double? workingHours,
    double? overtimeHours,
  }) async {
    try {
      final date = DateTime(timestamp.year, timestamp.month, timestamp.day);

      // Get existing record
      final existing = await getRecordForDate(
        employeeId: employeeId,
        date: date,
      );

      if (existing == null) {
        throw Exception('No check-in record found for today');
      }

      // Update with check-out
      final response = await _supabaseService.client
          .from('attendance_records')
          .update({
            'check_out': timestamp.toIso8601String(),
            'check_out_location': location,
            'working_hours': workingHours,
            'overtime_hours': overtimeHours,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', existing.id)
          .select()
          .single();

      return AttendanceRecord.fromJson(response);
    } catch (e) {
      throw Exception('Failed to check out: $e');
    }
  }

  /// Update attendance record (for manual entry or corrections)
  Future<AttendanceRecord> updateRecord(AttendanceRecord record) async {
    try {
      final response = await _supabaseService.client
          .from('attendance_records')
          .update({
            'check_in': record.checkIn?.toIso8601String(),
            'check_out': record.checkOut?.toIso8601String(),
            'working_hours': record.workingHours,
            'overtime_hours': record.overtimeHours,
            'status': record.status,
            'notes': record.notes,
            'is_manual_entry': record.isManualEntry,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', record.id)
          .select()
          .single();

      return AttendanceRecord.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update record: $e');
    }
  }

  /// Get today's attendance for employee
  Future<AttendanceRecord?> getTodayAttendance(String employeeId) async {
    return getRecordForDate(employeeId: employeeId, date: DateTime.now());
  }

  /// Check if employee has checked in today
  Future<bool> hasCheckedInToday(String employeeId) async {
    final record = await getTodayAttendance(employeeId);
    return record?.checkIn != null;
  }

  /// Check if employee has checked out today
  Future<bool> hasCheckedOutToday(String employeeId) async {
    final record = await getTodayAttendance(employeeId);
    return record?.checkOut != null;
  }
}
