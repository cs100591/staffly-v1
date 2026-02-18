/// Attendance Calculator - Core domain service for attendance calculations
class AttendanceCalculator {
  /// Calculate working hours between check-in and check-out
  static double calculateWorkingHours({
    required DateTime checkIn,
    required DateTime checkOut,
  }) {
    final difference = checkOut.difference(checkIn);
    final hours = difference.inMinutes / 60.0;
    return double.parse(hours.toStringAsFixed(2));
  }

  /// Calculate overtime hours
  ///
  /// OT only counts after reaching threshold (e.g., 1 hour)
  /// With full hour rounding (drop decimals)
  static double calculateOvertime({
    required double workingHours,
    required double standardHours,
    required double overtimeThreshold,
    bool roundToFullHour = true,
  }) {
    // Calculate excess hours
    double excessHours = workingHours - standardHours;

    // Only count if exceeds threshold
    if (excessHours < overtimeThreshold) {
      return 0;
    }

    if (roundToFullHour) {
      // Round down to full hour
      return excessHours.floor().toDouble();
    }

    return excessHours;
  }

  /// Determine attendance status based on check-in time
  static String determineStatus({
    required DateTime checkIn,
    required DateTime workStartTime,
    required int lateThresholdMinutes,
  }) {
    final difference = checkIn.difference(workStartTime);
    final minutesLate = difference.inMinutes;

    if (minutesLate > lateThresholdMinutes) {
      return 'late';
    }

    return 'present';
  }

  /// Check if date is weekend
  static bool isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }

  /// Check if date is workday (not weekend)
  static bool isWorkday(DateTime date) {
    return !isWeekend(date);
  }

  /// Calculate late minutes
  static int calculateLateMinutes({
    required DateTime checkIn,
    required DateTime workStartTime,
  }) {
    final difference = checkIn.difference(workStartTime);
    return difference.inMinutes > 0 ? difference.inMinutes : 0;
  }

  /// Calculate early leave minutes
  static int calculateEarlyLeaveMinutes({
    required DateTime checkOut,
    required DateTime workEndTime,
  }) {
    final difference = workEndTime.difference(checkOut);
    return difference.inMinutes > 0 ? difference.inMinutes : 0;
  }

  /// Format duration as HH:MM
  static String formatDuration(double hours) {
    final wholeHours = hours.floor();
    final minutes = ((hours - wholeHours) * 60).round();
    return '${wholeHours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  /// Parse time string (HH:MM) to DateTime
  static DateTime parseTime(String timeStr, DateTime baseDate) {
    final parts = timeStr.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
  }

  /// Get work start time for date
  static DateTime getWorkStartTime({
    required DateTime date,
    required String workStartTimeStr, // "09:00"
  }) {
    return parseTime(workStartTimeStr, date);
  }

  /// Get work end time for date
  static DateTime getWorkEndTime({
    required DateTime date,
    required String workEndTimeStr, // "18:00"
  }) {
    return parseTime(workEndTimeStr, date);
  }
}
