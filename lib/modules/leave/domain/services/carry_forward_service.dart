import 'package:staffly_v1/modules/leave/data/models/leave_policy_model.dart';
import 'package:staffly_v1/modules/leave/domain/services/leave_calculator.dart';

/// Carry Forward Service - Handles yearly leave balance carry forward
///
/// This service runs at year-end to:
/// 1. Calculate unused days
/// 2. Apply carry forward rules
/// 3. Create carry forward transactions
/// 4. Reset balances for new year
class CarryForwardService {
  /// Process year-end carry forward for an employee
  ///
  /// Returns map with:
  /// - carryForwardDays: Days carried to next year
  /// - forfeitedDays: Days lost due to limits
  /// - newBalance: Starting balance for new year
  static Map<String, double> processYearEnd({
    required double currentBalance,
    required double usedDays,
    required LeavePolicy policy,
    required int fromYear,
    required int toYear,
  }) {
    // Calculate unused days
    final unusedDays = currentBalance;

    // Calculate carry forward
    final carryForwardDays = LeaveCalculator.calculateCarryForward(
      unusedDays: unusedDays,
      policy: policy,
    );

    // Calculate forfeited days
    final forfeitedDays = unusedDays - carryForwardDays;

    // New year starting balance
    final newBalance = carryForwardDays;

    return {
      'unused_days': unusedDays,
      'carry_forward_days': carryForwardDays,
      'forfeited_days': forfeitedDays,
      'new_balance': newBalance,
    };
  }

  /// Check if carry forward has expired
  static bool hasExpired({
    required DateTime carryForwardDate,
    required int expiryMonths,
    required DateTime currentDate,
  }) {
    return LeaveCalculator.isCarryForwardExpired(
      carryForwardDate: carryForwardDate,
      expiryMonths: expiryMonths,
      currentDate: currentDate,
    );
  }

  /// Calculate expiry date for carry forward
  static DateTime calculateExpiryDate({
    required DateTime carryForwardDate,
    required int expiryMonths,
  }) {
    return DateTime(
      carryForwardDate.year,
      carryForwardDate.month + expiryMonths,
      carryForwardDate.day,
    );
  }

  /// Generate notes for carry forward transaction
  static String generateCarryForwardNotes({
    required double unusedDays,
    required double carryForwardDays,
    required double forfeitedDays,
    required int fromYear,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('Year-end balance carry forward from $fromYear');
    buffer.writeln('Unused days: ${unusedDays.toStringAsFixed(1)}');
    buffer.writeln('Carried forward: ${carryForwardDays.toStringAsFixed(1)}');
    if (forfeitedDays > 0) {
      buffer.writeln(
        'Forfeited: ${forfeitedDays.toStringAsFixed(1)} (exceeds limit)',
      );
    }
    return buffer.toString();
  }

  /// Generate notes for expiry transaction
  static String generateExpiryNotes({
    required double expiredDays,
    required DateTime expiryDate,
  }) {
    return 'Carry forward days expired on ${expiryDate.toIso8601String().split('T')[0]}. '
        '$expiredDays days forfeited.';
  }
}
