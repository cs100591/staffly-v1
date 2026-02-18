/// Overtime Calculator - Handles OT calculations with full hour rounding
class OvertimeCalculator {
  /// Calculate overtime hours with full hour rounding
  ///
  /// Rule: Only count full hours (drop decimals)
  /// Example: 2.7 hours → 2 hours
  /// Example: 3.1 hours → 3 hours
  static double calculateOvertimeHours({
    required DateTime startTime,
    required DateTime endTime,
    required double thresholdHours,
    bool applyRounding = true,
  }) {
    // Calculate total hours between start and end
    final difference = endTime.difference(startTime);
    final totalHours = difference.inMinutes / 60.0;

    // Subtract threshold (minimum OT hours)
    double otHours = totalHours - thresholdHours;

    // If less than threshold, no OT
    if (otHours <= 0) {
      return 0;
    }

    if (applyRounding) {
      // Full hour rounding - drop decimals
      return otHours.floor().toDouble();
    }

    return otHours;
  }

  /// Round to full hour (always floor)
  static double roundToFullHour(double hours) {
    return hours.floor().toDouble();
  }

  /// Check if OT meets minimum threshold
  static bool meetsThreshold({
    required double otHours,
    required double thresholdHours,
  }) {
    return otHours >= thresholdHours;
  }

  /// Calculate OT pay (basic calculation)
  static double calculateOTPay({
    required double otHours,
    required double hourlyRate,
    required double rateMultiplier,
  }) {
    return otHours * hourlyRate * rateMultiplier;
  }

  /// Validate OT request
  static Map<String, dynamic> validateOTRequest({
    required DateTime startTime,
    required DateTime endTime,
    required double thresholdHours,
  }) {
    final now = DateTime.now();

    // Check if end time is in the future
    if (endTime.isAfter(now)) {
      return {'isValid': false, 'error': 'End time cannot be in the future'};
    }

    // Check if start time is before end time
    if (startTime.isAfter(endTime)) {
      return {'isValid': false, 'error': 'Start time must be before end time'};
    }

    // Calculate OT hours
    final otHours = calculateOvertimeHours(
      startTime: startTime,
      endTime: endTime,
      thresholdHours: thresholdHours,
    );

    // Check if meets threshold
    if (otHours <= 0) {
      return {
        'isValid': false,
        'error': 'OT hours must be at least ${thresholdHours}h',
      };
    }

    return {'isValid': true, 'otHours': otHours};
  }

  /// Determine OT rate based on day type
  static double getOTRate({
    required DateTime date,
    required bool isPublicHoliday,
    required List<int> workDays, // 1=Mon, 7=Sun
  }) {
    if (isPublicHoliday) {
      return 3.0; // Public holiday: 3x
    }

    // Check if rest day (not in workDays)
    if (!workDays.contains(date.weekday)) {
      return 2.0; // Rest day: 2x
    }

    return 1.5; // Normal weekday: 1.5x
  }

  /// Format OT hours for display
  static String formatOTHours(double hours) {
    final fullHours = hours.floor();
    final minutes = ((hours - fullHours) * 60).round();

    if (minutes == 0) {
      return '$fullHours hr${fullHours != 1 ? 's' : ''}';
    }

    return '$fullHours hr${fullHours != 1 ? 's' : ''} $minutes min';
  }

  /// Calculate total OT for period
  static double calculateTotalOT(List<double> otHoursList) {
    return otHoursList.fold(0.0, (sum, hours) => sum + hours);
  }
}
