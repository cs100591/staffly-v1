import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/leave/data/models/leave_transaction_model.dart';

/// Leave Transaction Repository - Audit trail for all leave balance changes
class LeaveTransactionRepository {
  final SupabaseService _supabaseService;

  LeaveTransactionRepository(this._supabaseService);

  /// Get transactions for employee
  Future<List<LeaveTransaction>> getEmployeeTransactions({
    required String employeeId,
    String? policyId,
    int? year,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      var query = _supabaseService.client
          .from('leave_transactions')
          .select()
          .eq('employee_id', employeeId);

      if (policyId != null) {
        query = query.eq('policy_id', policyId);
      }

      if (year != null) {
        final startDate = DateTime(year, 1, 1).toIso8601String();
        final endDate = DateTime(year, 12, 31, 23, 59, 59).toIso8601String();
        query = query.gte('created_at', startDate).lte('created_at', endDate);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => LeaveTransaction.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get transactions: $e');
    }
  }

  /// Get transaction by ID
  Future<LeaveTransaction?> getTransactionById(String transactionId) async {
    try {
      final response = await _supabaseService.client
          .from('leave_transactions')
          .select()
          .eq('id', transactionId)
          .maybeSingle();

      if (response == null) return null;
      return LeaveTransaction.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get transaction: $e');
    }
  }

  /// Create transaction
  Future<LeaveTransaction> createTransaction({
    required String employeeId,
    required String policyId,
    String? requestId,
    required String transactionType,
    required double days,
    required double balanceBefore,
    required double balanceAfter,
    String? notes,
    String? createdBy,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('leave_transactions')
          .insert({
            'employee_id': employeeId,
            'policy_id': policyId,
            'request_id': requestId,
            'transaction_type': transactionType,
            'days': days,
            'balance_before': balanceBefore,
            'balance_after': balanceAfter,
            'notes': notes,
            'created_by': createdBy,
          })
          .select()
          .single();

      return LeaveTransaction.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create transaction: $e');
    }
  }

  /// Get transaction summary for employee
  Future<Map<String, double>> getTransactionSummary({
    required String employeeId,
    required String policyId,
    required int year,
  }) async {
    try {
      final startDate = DateTime(year, 1, 1).toIso8601String();
      final endDate = DateTime(year, 12, 31, 23, 59, 59).toIso8601String();

      final response = await _supabaseService.client
          .from('leave_transactions')
          .select('transaction_type, days')
          .eq('employee_id', employeeId)
          .eq('policy_id', policyId)
          .gte('created_at', startDate)
          .lte('created_at', endDate);

      final summary = <String, double>{
        TransactionTypes.accrual: 0,
        TransactionTypes.usage: 0,
        TransactionTypes.adjustment: 0,
        TransactionTypes.carryForward: 0,
        TransactionTypes.reset: 0,
        TransactionTypes.expired: 0,
      };

      for (final row in response as List) {
        final type = row['transaction_type'] as String;
        final days = (row['days'] as num).toDouble();
        summary[type] = (summary[type] ?? 0) + days;
      }

      return summary;
    } catch (e) {
      throw Exception('Failed to get transaction summary: $e');
    }
  }

  /// Get total accrued days for period
  Future<double> getTotalAccrued({
    required String employeeId,
    required String policyId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('leave_transactions')
          .select('days')
          .eq('employee_id', employeeId)
          .eq('policy_id', policyId)
          .eq('transaction_type', TransactionTypes.accrual)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      double total = 0;
      for (final row in response as List) {
        total += (row['days'] as num).toDouble();
      }
      return total;
    } catch (e) {
      return 0;
    }
  }

  /// Get total used days for period
  Future<double> getTotalUsed({
    required String employeeId,
    required String policyId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('leave_transactions')
          .select('days')
          .eq('employee_id', employeeId)
          .eq('policy_id', policyId)
          .eq('transaction_type', TransactionTypes.usage)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String());

      double total = 0;
      for (final row in response as List) {
        total += (row['days'] as num).toDouble().abs();
      }
      return total;
    } catch (e) {
      return 0;
    }
  }
}
