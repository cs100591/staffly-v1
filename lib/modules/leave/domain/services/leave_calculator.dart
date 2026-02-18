import 'package:staffly_v1/modules/leave/data/models/leave_policy_model.dart';
import 'package:staffly_v1/modules/leave/data/models/leave_transaction_model.dart';

/// Leave Calculator - Core domain service for all leave calculations
///
/// This is the heart of the leave module. All balance calculations
/// must go through this service to ensure consistency.
class LeaveCalculator {
  /// Calculate monthly accrual amount
  ///
  /// For annual accrual: allocates full amount on Jan 1
  /// For monthly accrual: allocates (days_per_year / 12) each month
  static double calculateMonthlyAccrual({
    required LeavePolicy policy,
    required int currentMonth,
  }) {
    switch (policy.accrualMethod) {
      case 'annual':
        // Annual accrual - only accrue in January
        if (currentMonth == 1) {
          return policy.daysPerYear;
        }
        return 0;

      case 'monthly':
        // Monthly accrual - equal amount each month
        return policy.daysPerYear / 12;

      default:
        return 0;
    }
  }

  /// Calculate prorated leave for new employees
  ///
  /// Based on join date and current date
  static double calculateProratedLeave({
    required double annualEntitlement,
    required DateTime joinDate,
    required DateTime calculationDate,
  }) {
    // If joined this year, calculate prorated amount
    if (joinDate.year == calculationDate.year) {
      final monthOfJoin = joinDate.month;
      final currentMonth = calculationDate.month;

      // Calculate remaining months in year (including current month)
      final remainingMonths = 13 - monthOfJoin;

      // Prorated = annual / 12 * remaining months
      final monthlyAccrual = annualEntitlement / 12;
      return monthlyAccrual * remainingMonths;
    }

    // If joined in previous years, full entitlement
    return annualEntitlement;
  }

  /// Calculate carry forward amount
  ///
  /// Takes into account max carry forward limit
  static double calculateCarryForward({
    required double unusedDays,
    required LeavePolicy policy,
  }) {
    if (!policy.carryForwardEnabled) {
      return 0;
    }

    if (policy.carryForwardMaxDays == null) {
      return unusedDays;
    }

    return unusedDays.clamp(0, policy.carryForwardMaxDays!);
  }

  /// Check if carry forward has expired
  static bool isCarryForwardExpired({
    required DateTime carryForwardDate,
    required int expiryMonths,
    required DateTime currentDate,
  }) {
    final expiryDate = DateTime(
      carryForwardDate.year,
      carryForwardDate.month + expiryMonths,
      carryForwardDate.day,
    );

    return currentDate.isAfter(expiryDate);
  }

  /// Calculate working days between two dates (excluding weekends)
  static int calculateWorkingDays({
    required DateTime startDate,
    required DateTime endDate,
    List<int>? excludedWeekdays, // 1=Mon, 7=Sun
  }) {
    excludedWeekdays ??= [6, 7]; // Default: Sat, Sun

    int workingDays = 0;
    DateTime current = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);

    while (!current.isAfter(end)) {
      // Check if weekday is excluded (6=Sat, 7=Sun)
      if (!excludedWeekdays.contains(current.weekday)) {
        workingDays++;
      }
      current = current.add(const Duration(days: 1));
    }

    return workingDays;
  }

  /// Calculate leave days requested
  ///
  /// Handles half days and working days only
  static double calculateLeaveDays({
    required DateTime startDate,
    required DateTime endDate,
    bool isHalfDay = false,
    String? halfDayType, // 'morning' or 'afternoon'
    List<DateTime>? holidays,
  }) {
    if (isHalfDay) {
      return 0.5;
    }

    // Calculate working days between dates
    int workingDays = calculateWorkingDays(
      startDate: startDate,
      endDate: endDate,
    );

    // Subtract holidays if provided
    if (holidays != null && holidays.isNotEmpty) {
      for (final holiday in holidays) {
        // Check if holiday falls within range and is not weekend
        if (!holiday.isBefore(startDate) &&
            !holiday.isAfter(endDate) &&
            holiday.weekday != DateTime.saturday &&
            holiday.weekday != DateTime.sunday) {
          workingDays--;
        }
      }
    }

    return workingDays.toDouble();
  }

  /// Calculate current balance from transactions
  static double calculateCurrentBalance({
    required List<LeaveTransaction> transactions,
  }) {
    if (transactions.isEmpty) {
      return 0;
    }

    // Get most recent transaction's balance_after
    final latestTransaction = transactions.reduce(
      (a, b) => a.createdAt.isAfter(b.createdAt) ? a : b,
    );

    return latestTransaction.balanceAfter;
  }

  /// Calculate balance at specific date
  static double calculateBalanceAtDate({
    required List<LeaveTransaction> transactions,
    required DateTime date,
  }) {
    // Filter transactions up to date
    final relevantTransactions = transactions
        .where((t) => !t.createdAt.isAfter(date))
        .toList();

    if (relevantTransactions.isEmpty) {
      return 0;
    }

    // Get most recent transaction's balance_after
    final latestTransaction = relevantTransactions.reduce(
      (a, b) => a.createdAt.isAfter(b.createdAt) ? a : b,
    );

    return latestTransaction.balanceAfter;
  }

  /// Validate if leave request is within balance
  static bool hasSufficientBalance({
    required double requestedDays,
    required double currentBalance,
    required double pendingDays,
  }) {
    final availableBalance = currentBalance - pendingDays;
    return requestedDays <= availableBalance;
  }

  /// Calculate year-end reset
  ///
  /// Reset balance and calculate carry forward
  static Map<String, double> calculateYearEndReset({
    required double currentBalance,
    required double usedDays,
    required LeavePolicy policy,
  }) {
    final unusedDays = currentBalance;

    double carryForwardDays = 0;
    if (policy.carryForwardEnabled) {
      carryForwardDays = calculateCarryForward(
        unusedDays: unusedDays,
        policy: policy,
      );
    }

    return {
      'unused_days': unusedDays,
      'carry_forward_days': carryForwardDays,
      'forfeited_days': unusedDays - carryForwardDays,
      'new_balance': carryForwardDays, // New year starts with carry forward
    };
  }

  /// Generate balance snapshot
  ///
  /// Creates a snapshot of current balance state for approval records
  static Map<String, dynamic> generateBalanceSnapshot({
    required double allocatedDays,
    required double usedDays,
    required double pendingDays,
    required double carriedForwardDays,
    required DateTime asOfDate,
  }) {
    final currentBalance =
        allocatedDays + carriedForwardDays - usedDays - pendingDays;

    return {
      'as_of_date': asOfDate.toIso8601String(),
      'allocated_days': allocatedDays,
      'carried_forward_days': carriedForwardDays,
      'used_days': usedDays,
      'pending_days': pendingDays,
      'current_balance': currentBalance,
      'available_balance': currentBalance - pendingDays,
    };
  }
}
