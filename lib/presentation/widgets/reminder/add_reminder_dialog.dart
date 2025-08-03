import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/epg_program.dart';
import '../../../domain/entities/reminder.dart';
import '../../blocs/reminder/reminder_bloc.dart';
import '../../blocs/reminder/reminder_event.dart';

class AddReminderDialog extends StatefulWidget {
  final EpgProgram? program;
  final Reminder? existingReminder;
  final String? channelName;

  const AddReminderDialog({
    super.key,
    this.program,
    this.existingReminder,
    this.channelName,
  });

  @override
  State<AddReminderDialog> createState() => _AddReminderDialogState();
}

class _AddReminderDialogState extends State<AddReminderDialog>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  ReminderAction _selectedAction = ReminderAction.notificationOnly;
  int _selectedMinutes = 5;
  bool _isEnabled = true;

  final List<int> _reminderMinutes = [1, 5, 10, 15, 30];

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Initialize values from existing reminder
    if (widget.existingReminder != null) {
      _selectedAction = widget.existingReminder!.action;
      _selectedMinutes = widget.existingReminder!.minutesBefore;
      _isEnabled = widget.existingReminder!.isActive;
    }

    // Start animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    _buildHeader(),

                    const SizedBox(height: 24),

                    // Program Information
                    if (widget.program != null) _buildProgramInfo(),

                    const SizedBox(height: 24),

                    // Reminder Action Options
                    _buildActionOptions(),

                    const SizedBox(height: 20),

                    // Timing Options
                    _buildTimingOptions(),

                    const SizedBox(height: 20),

                    // Master Switch
                    _buildMasterSwitch(),

                    const SizedBox(height: 24),

                    // Action Buttons
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final isEditing = widget.existingReminder != null;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isEditing ? Icons.edit : Icons.notifications,
            color: Theme.of(context).primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'Edit Reminder' : 'Add Reminder',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                isEditing
                    ? 'Modify your reminder settings'
                    : 'Set up a new reminder',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgramInfo() {
    final program = widget.program!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tv, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                'Program Information',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            program.title,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '${_formatTime(program.startTime)} - ${_formatTime(program.endTime)}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
          if (widget.channelName != null) ...[
            const SizedBox(height: 4),
            Text(
              'Channel: ${widget.channelName}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reminder Action',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        _buildActionOption(
          value: ReminderAction.notificationOnly,
          title: 'Notification Only',
          subtitle: 'Show notification when program starts',
          icon: Icons.notifications,
        ),
        const SizedBox(height: 8),
        _buildActionOption(
          value: ReminderAction.autoSwitch,
          title: 'Auto Switch Channel',
          subtitle: 'Automatically switch to channel with countdown',
          icon: Icons.swap_horiz,
        ),
      ],
    );
  }

  Widget _buildActionOption({
    required ReminderAction value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedAction == value;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedAction = value;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<ReminderAction>(
              value: value,
              groupValue: _selectedAction,
              onChanged: (newValue) {
                setState(() {
                  _selectedAction = newValue!;
                });
              },
              activeColor: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey[600],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Theme.of(context).primaryColor : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimingOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Remind Before Program',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedMinutes,
              isExpanded: true,
              items: _reminderMinutes.map((minutes) {
                return DropdownMenuItem<int>(
                  value: minutes,
                  child: Text('$minutes minutes'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMinutes = value!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMasterSwitch() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enable Reminder',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                'Turn this reminder on or off',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Switch(
          value: _isEnabled,
          onChanged: (value) {
            setState(() {
              _isEnabled = value;
            });
          },
          activeColor: Theme.of(context).primaryColor,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final isEditing = widget.existingReminder != null;

    return Row(
      children: [
        if (isEditing) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: _deleteReminder,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Delete'),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _saveReminder,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text(isEditing ? 'Update' : 'Save'),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _saveReminder() {
    final reminderBloc = context.read<ReminderBloc>();

    if (widget.existingReminder != null) {
      // Update existing reminder
      final updatedReminder = widget.existingReminder!.copyWith(
        action: _selectedAction,
        minutesBefore: _selectedMinutes,
        isActive: _isEnabled,
        scheduledTime:
            widget.program?.startTime.subtract(
              Duration(minutes: _selectedMinutes),
            ) ??
            widget.existingReminder!.scheduledTime,
      );

      reminderBloc.add(UpdateReminderEvent(reminder: updatedReminder));
    } else if (widget.program != null) {
      // Create new reminder
      final reminder = Reminder(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: widget.program!.title,
        channelId: widget.program!.channelId,
        scheduledTime: widget.program!.startTime.subtract(
          Duration(minutes: _selectedMinutes),
        ),
        type: ReminderType.program,
        action: _selectedAction,
        minutesBefore: _selectedMinutes,
        isActive: _isEnabled,
        metadata: {
          'programId': widget.program!.id,
          'startTime': widget.program!.startTime.toIso8601String(),
          'endTime': widget.program!.endTime.toIso8601String(),
        },
      );

      reminderBloc.add(AddReminderEvent(reminder: reminder));
    }

    Navigator.of(context).pop();
  }

  void _deleteReminder() {
    if (widget.existingReminder != null) {
      final reminderBloc = context.read<ReminderBloc>();
      reminderBloc.add(
        DeleteReminderEvent(reminderId: widget.existingReminder!.id),
      );
      Navigator.of(context).pop();
    }
  }
}
