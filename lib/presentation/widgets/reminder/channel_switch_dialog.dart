import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/reminder.dart';
import '../../blocs/reminder/reminder_bloc.dart';
import '../../blocs/reminder/reminder_event.dart';

class ChannelSwitchDialog extends StatefulWidget {
  final Reminder reminder;
  final String? currentChannelId;
  final VoidCallback? onChannelSwitch;

  const ChannelSwitchDialog({
    super.key,
    required this.reminder,
    this.currentChannelId,
    this.onChannelSwitch,
  });

  @override
  State<ChannelSwitchDialog> createState() => _ChannelSwitchDialogState();
}

class _ChannelSwitchDialogState extends State<ChannelSwitchDialog>
    with TickerProviderStateMixin {
  late AnimationController _countdownController;
  late AnimationController _pulseController;
  late Animation<double> _countdownAnimation;
  late Animation<double> _pulseAnimation;

  int _countdownSeconds = 10;
  bool _isAutoSwitching = false;

  @override
  void initState() {
    super.initState();

    // Initialize countdown animation
    _countdownController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );

    _countdownAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _countdownController, curve: Curves.linear),
    );

    // Initialize pulse animation for urgent countdown
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start countdown
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _countdownController.forward();

    // Update countdown every second
    _countdownController.addListener(() {
      final remainingSeconds = (10 * _countdownAnimation.value).round();
      if (remainingSeconds != _countdownSeconds) {
        setState(() {
          _countdownSeconds = remainingSeconds;
        });

        // Start pulse animation when countdown is ≤ 3 seconds
        if (_countdownSeconds <= 3 && _countdownSeconds > 0) {
          _pulseController.repeat(reverse: true);
        }
      }

      // Auto-switch when countdown reaches 0
      if (_countdownSeconds == 0 && !_isAutoSwitching) {
        _isAutoSwitching = true;
        _performChannelSwitch();
      }
    });
  }

  void _performChannelSwitch() {
    // Stop animations
    _countdownController.stop();
    _pulseController.stop();

    // Trigger channel switch
    widget.onChannelSwitch?.call();

    // Close dialog
    Navigator.of(context).pop(true);
  }

  void _snoozeReminder() {
    // Stop countdown
    _countdownController.stop();
    _pulseController.stop();

    // Add 5 minutes to reminder
    final reminderBloc = context.read<ReminderBloc>();
    reminderBloc.add(
      SnoozeReminderEvent(reminderId: widget.reminder.id, minutes: 5),
    );

    // Close dialog
    Navigator.of(context).pop(false);
  }

  void _cancelReminder() {
    // Stop countdown
    _countdownController.stop();
    _pulseController.stop();

    // Dismiss reminder
    final reminderBloc = context.read<ReminderBloc>();
    reminderBloc.add(DismissReminderEvent(reminderId: widget.reminder.id));

    // Close dialog
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = _countdownSeconds <= 3;
    final countdownColor = isUrgent ? Colors.red : Colors.blue;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with icon and title
            _buildHeader(),

            const SizedBox(height: 20),

            // Program information
            _buildProgramInfo(),

            const SizedBox(height: 24),

            // Countdown display
            _buildCountdownDisplay(countdownColor, isUrgent),

            const SizedBox(height: 24),

            // Action buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.swap_horiz, color: Colors.blue, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Channel Switch Reminder',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                'Your program is about to start',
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
                'Program Details',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.reminder.title,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Channel: ${widget.reminder.channelName ?? 'Unknown'}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            'Starts in: ${_formatTimeUntilStart()}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownDisplay(Color countdownColor, bool isUrgent) {
    return Column(
      children: [
        Text(
          'Auto-switching in',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: isUrgent ? _pulseAnimation : _countdownAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: isUrgent ? _pulseAnimation.value : 1.0,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: countdownColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: countdownColor, width: 3),
                ),
                child: Center(
                  child: Text(
                    '$_countdownSeconds',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: countdownColor,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'seconds',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Watch Now button (primary action)
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _performChannelSwitch,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text(
              'Watch Now',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Secondary actions row
        Row(
          children: [
            // Remind +5min button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _snoozeReminder,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  side: BorderSide(color: Colors.orange),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.snooze, size: 18),
                label: const Text('+5min'),
              ),
            ),

            const SizedBox(width: 12),

            // Cancel button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _cancelReminder,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                  side: BorderSide(color: Colors.grey[400]!),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTimeUntilStart() {
    final now = DateTime.now();
    final startTime = widget.reminder.scheduledTime;
    final difference = startTime.difference(now);

    if (difference.isNegative) {
      return 'Starting now';
    }

    final minutes = difference.inMinutes;
    final seconds = difference.inSeconds % 60;

    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}
