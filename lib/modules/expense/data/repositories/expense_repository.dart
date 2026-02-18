import 'dart:typed_data';
import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/expense/data/models/expense_model.dart';

/// Expense Repository
class ExpenseRepository {
  final SupabaseService _supabaseService;

  ExpenseRepository(this._supabaseService);

  /// Get expenses for employee
  Future<List<Expense>> getEmployeeExpenses({
    required String employeeId,
    String? status,
    int limit = 50,
  }) async {
    try {
      var query = _supabaseService.client
          .from('expenses')
          .select()
          .eq('employee_id', employeeId);

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List).map((json) => Expense.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get expenses: $e');
    }
  }

  /// Get pending expenses for workspace (manager view)
  Future<List<Expense>> getPendingExpenses(String workspaceId) async {
    try {
      // Join with employees to get workspace_id
      final response = await _supabaseService.client
          .from('expenses')
          .select('*, employees!inner(workspace_id)')
          .eq('employees.workspace_id', workspaceId)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return (response as List).map((json) => Expense.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get pending expenses: $e');
    }
  }

  /// Create expense
  Future<Expense> createExpense({
    required String employeeId,
    required String category,
    required double amount,
    required DateTime date,
    String currency = 'MYR',
    String? description,
    String? receiptUrl,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('expenses')
          .insert({
            'employee_id': employeeId,
            'category': category,
            'amount': amount,
            'currency': currency,
            'date': date.toIso8601String().split('T')[0],
            'description': description,
            'receipt_url': receiptUrl,
            'status': 'pending',
          })
          .select()
          .single();

      return Expense.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  /// Upload receipt
  Future<String> uploadReceipt({
    required String expenseId,
    required Uint8List file,
    String? contentType,
  }) async {
    try {
      final path = 'receipts/$expenseId/receipt.jpg';

      final url = await _supabaseService.uploadFile(
        bucket: 'expense-receipts',
        path: path,
        file: file,
        contentType: contentType,
      );

      // Update expense with receipt URL
      await _supabaseService.client
          .from('expenses')
          .update({'receipt_url': url})
          .eq('id', expenseId);

      return url;
    } catch (e) {
      throw Exception('Failed to upload receipt: $e');
    }
  }

  /// Approve expense
  Future<Expense> approveExpense({
    required String expenseId,
    required String approverId,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('expenses')
          .update({
            'status': 'approved',
            'approved_by': approverId,
            'approved_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', expenseId)
          .select()
          .single();

      return Expense.fromJson(response);
    } catch (e) {
      throw Exception('Failed to approve expense: $e');
    }
  }

  /// Reject expense
  Future<Expense> rejectExpense({
    required String expenseId,
    required String approverId,
    required String reason,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('expenses')
          .update({
            'status': 'rejected',
            'approved_by': approverId,
            'rejection_reason': reason,
            'approved_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', expenseId)
          .select()
          .single();

      return Expense.fromJson(response);
    } catch (e) {
      throw Exception('Failed to reject expense: $e');
    }
  }

  /// Get expense statistics
  Future<Map<String, dynamic>> getExpenseStats(String employeeId) async {
    try {
      final response = await _supabaseService.client
          .from('expenses')
          .select('status, amount')
          .eq('employee_id', employeeId);

      double totalPending = 0;
      double totalApproved = 0;
      double totalRejected = 0;
      int countPending = 0;
      int countApproved = 0;
      int countRejected = 0;

      for (final row in response as List) {
        final status = row['status'] as String;
        final amount = (row['amount'] as num).toDouble();

        switch (status) {
          case 'pending':
            totalPending += amount;
            countPending++;
            break;
          case 'approved':
            totalApproved += amount;
            countApproved++;
            break;
          case 'rejected':
            totalRejected += amount;
            countRejected++;
            break;
        }
      }

      return {
        'total_pending': totalPending,
        'total_approved': totalApproved,
        'total_rejected': totalRejected,
        'count_pending': countPending,
        'count_approved': countApproved,
        'count_rejected': countRejected,
        'total_submitted': countPending + countApproved + countRejected,
      };
    } catch (e) {
      return {
        'total_pending': 0.0,
        'total_approved': 0.0,
        'total_rejected': 0.0,
        'count_pending': 0,
        'count_approved': 0,
        'count_rejected': 0,
        'total_submitted': 0,
      };
    }
  }
}
