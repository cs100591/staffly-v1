import 'package:staffly_v1/core/services/supabase_service.dart';
import 'package:staffly_v1/modules/workspace/data/models/holiday_model.dart';

/// Holiday Repository
class HolidayRepository {
  final SupabaseService _supabaseService;

  HolidayRepository(this._supabaseService);

  /// Get all holidays for workspace
  Future<List<Holiday>> getHolidays({
    required String workspaceId,
    int? year,
  }) async {
    try {
      var query = _supabaseService.client
          .from('holidays')
          .select()
          .or('workspace_id.eq.$workspaceId,workspace_id.is.null');

      if (year != null) {
        final startDate = DateTime(year, 1, 1).toIso8601String().split('T')[0];
        final endDate = DateTime(year, 12, 31).toIso8601String().split('T')[0];
        query = query.gte('date', startDate).lte('date', endDate);
      }

      final response = await query.order('date');

      return (response as List).map((json) => Holiday.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get holidays: $e');
    }
  }

  /// Create holiday
  Future<Holiday> createHoliday({
    required String workspaceId,
    required String name,
    String? nameLocal,
    required DateTime date,
    String type = HolidayTypes.company,
    String? stateCode,
    bool isRecurring = false,
  }) async {
    try {
      final response = await _supabaseService.client
          .from('holidays')
          .insert({
            'workspace_id': workspaceId,
            'name': name,
            'name_local': nameLocal,
            'date': date.toIso8601String().split('T')[0],
            'type': type,
            'state_code': stateCode,
            'is_recurring': isRecurring,
          })
          .select()
          .single();

      return Holiday.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create holiday: $e');
    }
  }

  /// Update holiday
  Future<Holiday> updateHoliday(Holiday holiday) async {
    try {
      final response = await _supabaseService.client
          .from('holidays')
          .update({
            'name': holiday.name,
            'name_local': holiday.nameLocal,
            'date': holiday.date.toIso8601String().split('T')[0],
            'type': holiday.type,
            'state_code': holiday.stateCode,
            'is_recurring': holiday.isRecurring,
          })
          .eq('id', holiday.id)
          .select()
          .single();

      return Holiday.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update holiday: $e');
    }
  }

  /// Delete holiday
  Future<void> deleteHoliday(String holidayId) async {
    try {
      await _supabaseService.client
          .from('holidays')
          .delete()
          .eq('id', holidayId);
    } catch (e) {
      throw Exception('Failed to delete holiday: $e');
    }
  }

  /// Import default Malaysia holidays
  Future<void> importDefaultHolidays({
    required String workspaceId,
    required int year,
  }) async {
    try {
      final holidays = getDefaultMalaysiaHolidays(year);

      for (final holiday in holidays) {
        await _supabaseService.client.from('holidays').insert({
          'workspace_id': workspaceId,
          'name': holiday.name,
          'name_local': holiday.nameLocal,
          'date': holiday.date.toIso8601String().split('T')[0],
          'type': holiday.type,
          'state_code': holiday.stateCode,
          'is_recurring': holiday.isRecurring,
        });
      }
    } catch (e) {
      throw Exception('Failed to import holidays: $e');
    }
  }

  /// Check if date is holiday
  Future<bool> isHoliday({
    required String workspaceId,
    required DateTime date,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await _supabaseService.client
          .from('holidays')
          .select()
          .eq('workspace_id', workspaceId)
          .eq('date', dateStr)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }
}
