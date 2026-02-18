import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:staffly_v1/config/theme.dart';
import 'package:staffly_v1/modules/workspace/data/models/holiday_model.dart';
import 'package:staffly_v1/modules/workspace/data/repositories/holiday_repository.dart';
import 'package:staffly_v1/modules/workspace/presentation/providers/workspace_provider.dart';
import 'package:staffly_v1/shared/widgets/widgets.dart';
import 'package:staffly_v1/core/services/supabase_service.dart';

class HolidayManagementPage extends ConsumerStatefulWidget {
  const HolidayManagementPage({super.key});

  @override
  ConsumerState<HolidayManagementPage> createState() =>
      _HolidayManagementPageState();
}

class _HolidayManagementPageState extends ConsumerState<HolidayManagementPage> {
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final workspaceAsync = ref.watch(currentWorkspaceNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Holidays'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Show add holiday dialog
              _showAddHolidayDialog(context);
            },
          ),
        ],
      ),
      body: workspaceAsync.when(
        data: (workspace) {
          if (workspace == null) {
            return const Center(child: Text('No workspace found'));
          }

          return Column(
            children: [
              // Year selector
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () {
                        setState(() {
                          _selectedYear--;
                        });
                      },
                    ),
                    Text(_selectedYear.toString(), style: AppTypography.h3),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        setState(() {
                          _selectedYear++;
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Import default holidays button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: SButton.secondary(
                  onPressed: () => _importDefaultHolidays(workspace.id),
                  label: 'Import Malaysia Public Holidays',
                  icon: Icons.download,
                  isFullWidth: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Holidays list
              Expanded(child: _buildHolidaysList(workspace.id)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildHolidaysList(String workspaceId) {
    final holidayRepository = HolidayRepository(SupabaseService());

    return FutureBuilder<List<Holiday>>(
      future: holidayRepository.getHolidays(
        workspaceId: workspaceId,
        year: _selectedYear,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final holidays = snapshot.data ?? [];

        if (holidays.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 64,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No holidays for $_selectedYear',
                  style: AppTypography.h4.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Add holidays manually or import defaults',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: holidays.length,
          itemBuilder: (context, index) {
            final holiday = holidays[index];
            return _buildHolidayCard(holiday);
          },
        );
      },
    );
  }

  Widget _buildHolidayCard(Holiday holiday) {
    Color typeColor;
    switch (holiday.type) {
      case HolidayTypes.public:
        typeColor = AppColors.success;
        break;
      case HolidayTypes.state:
        typeColor = AppColors.warning;
        break;
      case HolidayTypes.company:
        typeColor = AppColors.primary;
        break;
      default:
        typeColor = AppColors.textMuted;
    }

    return SCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 60,
            decoration: BoxDecoration(
              color: typeColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holiday.name,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(holiday.date),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        HolidayTypes.labels[holiday.type] ?? holiday.type,
                        style: AppTypography.caption.copyWith(
                          color: typeColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (holiday.stateCode != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundTertiary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          MalaysianStates.getStateName(holiday.stateCode!) ??
                              holiday.stateCode!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'delete') {
                _deleteHoliday(holiday);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: AppColors.danger),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _importDefaultHolidays(String workspaceId) async {
    try {
      final holidayRepository = HolidayRepository(SupabaseService());

      await holidayRepository.importDefaultHolidays(
        workspaceId: workspaceId,
        year: _selectedYear,
      );

      setState(() {}); // Refresh list

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Malaysia public holidays imported successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to import holidays: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _deleteHoliday(Holiday holiday) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Holiday'),
        content: Text('Are you sure you want to delete "${holiday.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          SButton.danger(
            onPressed: () => Navigator.pop(context, true),
            label: 'Delete',
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final holidayRepository = HolidayRepository(SupabaseService());

        await holidayRepository.deleteHoliday(holiday.id);
        setState(() {}); // Refresh list

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Holiday deleted'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete holiday: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _showAddHolidayDialog(BuildContext context) {
    // TODO: Implement add holiday dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Holiday'),
        content: const Text('Add holiday form coming soon'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
