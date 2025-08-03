import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/reminder.dart';
import '../../blocs/reminder/reminder_bloc.dart';
import '../../blocs/reminder/reminder_event.dart';
import '../../blocs/reminder/reminder_state.dart';
import '../../widgets/reminder/add_reminder_dialog.dart';
import '../../widgets/reminder/channel_switch_dialog.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  @override
  void initState() {
    super.initState();
    // Load reminders when page opens
    context.read<ReminderBloc>().add(const LoadRemindersEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
            tooltip: 'Reminder Settings',
          ),
        ],
      ),
      body: BlocConsumer<ReminderBloc, ReminderState>(
        listener: (context, state) {
          // Handle reminder actions
          if (state is ReminderActionState && state.showCountdownDialog) {
            _showChannelSwitchDialog(state.reminder, state.currentChannelId);
          }
        },
        builder: (context, state) {
          if (state is ReminderLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ReminderError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load reminders',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ReminderBloc>().add(
                        const LoadRemindersEvent(),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ReminderLoaded) {
            return _buildReminderList(state);
          }

          return const Center(child: Text('No reminders available'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddReminderDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildReminderList(ReminderLoaded state) {
    final upcomingReminders = state.upcomingReminders;
    final pastReminders = state.pastReminders;

    return CustomScrollView(
      slivers: [
        // Master settings section
        SliverToBoxAdapter(child: _buildMasterSettings(state)),

        // Upcoming reminders section
        if (upcomingReminders.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _buildSectionHeader(
              'Upcoming Reminders',
              upcomingReminders.length,
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final reminder = upcomingReminders[index];
              return _buildReminderCard(reminder, state, isUpcoming: true);
            }, childCount: upcomingReminders.length),
          ),
        ],

        // Past reminders section
        if (pastReminders.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _buildSectionHeader('Past Reminders', pastReminders.length),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final reminder = pastReminders[index];
              return _buildReminderCard(reminder, state, isUpcoming: false);
            }, childCount: pastReminders.length),
          ),
        ],

        // Empty state
        if (upcomingReminders.isEmpty && pastReminders.isEmpty)
          SliverFillRemaining(child: _buildEmptyState()),
      ],
    );
  }

  Widget _buildMasterSettings(ReminderLoaded state) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              Text(
                'Master Settings',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Global enable/disable switch
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enable All Reminders',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Turn all reminders on or off',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Switch(
                value: state.globalEnabled,
                onChanged: (value) {
                  context.read<ReminderBloc>().add(
                    UpdateReminderSettingsEvent(
                      globalEnabled: value,
                      defaultReminderMinutes: state.defaultReminderMinutes,
                      notificationSoundEnabled: state.notificationSoundEnabled,
                    ),
                  );
                },
                activeColor: Theme.of(context).primaryColor,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Default reminder time
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Default Reminder Time',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${state.defaultReminderMinutes} minutes before',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: _showDefaultTimeDialog,
                tooltip: 'Edit default time',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(
    Reminder reminder,
    ReminderLoaded state, {
    required bool isUpcoming,
  }) {
    final countdown = state.getReminderCountdown(reminder);
    final isDue = state.isReminderDue(reminder);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: _buildReminderIcon(reminder, isDue),
        title: Text(
          reminder.title,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Channel: ${reminder.channelName ?? 'Unknown'}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 2),
            Text(
              'Action: ${_getActionText(reminder.action)}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: isDue ? Colors.red : Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  countdown,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDue ? Colors.red : Colors.grey[600],
                    fontWeight: isDue ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Enable/disable toggle
            Switch(
              value: reminder.isActive,
              onChanged: (value) {
                context.read<ReminderBloc>().add(
                  ToggleReminderEvent(
                    reminderId: reminder.id,
                    isEnabled: value,
                  ),
                );
              },
              activeColor: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            // More options menu
            PopupMenuButton<String>(
              onSelected: (value) => _handleReminderAction(value, reminder),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'snooze',
                  child: Row(
                    children: [
                      Icon(Icons.snooze),
                      SizedBox(width: 8),
                      Text('Snooze +5min'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderIcon(Reminder reminder, bool isDue) {
    Color iconColor;
    IconData iconData;

    if (isDue) {
      iconColor = Colors.red;
      iconData = Icons.notifications_active;
    } else if (!reminder.isActive) {
      iconColor = Colors.grey;
      iconData = Icons.notifications_off;
    } else {
      iconColor = Colors.blue;
      iconData = Icons.notifications;
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(iconData, color: iconColor, size: 24),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Reminders',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first reminder to get started',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddReminderDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Reminder'),
          ),
        ],
      ),
    );
  }

  String _getActionText(ReminderAction action) {
    switch (action) {
      case ReminderAction.notificationOnly:
        return 'Notification Only';
      case ReminderAction.autoSwitch:
        return 'Auto Switch Channel';
      case ReminderAction.recordProgram:
        return 'Record Program';
    }
  }

  void _handleReminderAction(String action, Reminder reminder) {
    final reminderBloc = context.read<ReminderBloc>();

    switch (action) {
      case 'edit':
        _showEditReminderDialog(reminder);
        break;
      case 'snooze':
        reminderBloc.add(
          SnoozeReminderEvent(reminderId: reminder.id, minutes: 5),
        );
        break;
      case 'delete':
        _showDeleteConfirmation(reminder);
        break;
    }
  }

  void _showAddReminderDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddReminderDialog(),
    );
  }

  void _showEditReminderDialog(Reminder reminder) {
    showDialog(
      context: context,
      builder: (context) => AddReminderDialog(existingReminder: reminder),
    );
  }

  void _showDeleteConfirmation(Reminder reminder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: Text('Are you sure you want to delete "${reminder.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ReminderBloc>().add(
                DeleteReminderEvent(reminderId: reminder.id),
              );
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showChannelSwitchDialog(Reminder reminder, String? currentChannelId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChannelSwitchDialog(
        reminder: reminder,
        currentChannelId: currentChannelId,
        onChannelSwitch: () {
          // Handle channel switch logic here
          // This would typically involve switching to the reminder's channel
        },
      ),
    );
  }

  void _showSettingsDialog() {
    // Show master settings dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reminder Settings'),
        content: const Text('Settings dialog implementation'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDefaultTimeDialog() {
    // Show dialog to change default reminder time
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Reminder Time'),
        content: const Text('Default time dialog implementation'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
