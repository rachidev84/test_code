import 'package:equatable/equatable.dart';
import '../../../domain/entities/reminder.dart';

abstract class ReminderState extends Equatable {
  const ReminderState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ReminderInitial extends ReminderState {
  const ReminderInitial();
}

/// Loading reminders
class ReminderLoading extends ReminderState {
  const ReminderLoading();
}

/// Reminders loaded successfully
class ReminderLoaded extends ReminderState {
  final List<Reminder> reminders;
  final Reminder? triggeredReminder;
  final bool globalEnabled;
  final int defaultReminderMinutes;
  final bool notificationSoundEnabled;
  final bool hasError;

  const ReminderLoaded({
    required this.reminders,
    this.triggeredReminder,
    this.globalEnabled = true,
    this.defaultReminderMinutes = 5,
    this.notificationSoundEnabled = true,
    this.hasError = false,
  });

  /// Get active reminders only
  List<Reminder> get activeReminders {
    return reminders.where((r) => r.isActive).toList();
  }

  /// Get upcoming reminders (due within next 24 hours)
  List<Reminder> get upcomingReminders {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    return activeReminders.where((r) {
      return r.scheduledTime.isAfter(now) && r.scheduledTime.isBefore(tomorrow);
    }).toList();
  }

  /// Get past reminders (older than current time)
  List<Reminder> get pastReminders {
    final now = DateTime.now();
    return reminders.where((r) => r.scheduledTime.isBefore(now)).toList();
  }

  /// Get due reminders (should be triggered now)
  List<Reminder> get dueReminders {
    final now = DateTime.now();
    return activeReminders.where((r) {
      final reminderTime = r.scheduledTime;
      final timeDiff = now.difference(reminderTime).inMinutes;
      return timeDiff >= 0 && timeDiff <= 1; // Due within 1 minute
    }).toList();
  }

  /// Check if a specific reminder is due
  bool isReminderDue(Reminder reminder) {
    final now = DateTime.now();
    final reminderTime = reminder.scheduledTime;
    final timeDiff = now.difference(reminderTime).inMinutes;
    return timeDiff >= 0 && timeDiff <= 1;
  }

  /// Get countdown text for a reminder
  String getReminderCountdown(Reminder reminder) {
    final now = DateTime.now();
    final reminderTime = reminder.scheduledTime;

    if (reminderTime.isBefore(now)) {
      return 'Due now';
    }

    final difference = reminderTime.difference(now);
    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '${difference.inSeconds}s';
    }
  }

  /// Create a copy with updated properties
  ReminderLoaded copyWith({
    List<Reminder>? reminders,
    Reminder? triggeredReminder,
    bool? globalEnabled,
    int? defaultReminderMinutes,
    bool? notificationSoundEnabled,
    bool? hasError,
  }) {
    return ReminderLoaded(
      reminders: reminders ?? this.reminders,
      triggeredReminder: triggeredReminder ?? this.triggeredReminder,
      globalEnabled: globalEnabled ?? this.globalEnabled,
      defaultReminderMinutes:
          defaultReminderMinutes ?? this.defaultReminderMinutes,
      notificationSoundEnabled:
          notificationSoundEnabled ?? this.notificationSoundEnabled,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  List<Object?> get props => [
    reminders,
    triggeredReminder,
    globalEnabled,
    defaultReminderMinutes,
    notificationSoundEnabled,
    hasError,
  ];
}

/// Error state with message
class ReminderError extends ReminderState {
  final String message;
  final List<Reminder>? cachedReminders;

  const ReminderError({required this.message, this.cachedReminders});

  @override
  List<Object?> get props => [message, cachedReminders];
}

/// Reminder action state (for dialogs)
class ReminderActionState extends ReminderState {
  final Reminder reminder;
  final ReminderAction action;
  final bool showCountdownDialog;
  final int countdownSeconds;
  final String? currentChannelId;

  const ReminderActionState({
    required this.reminder,
    required this.action,
    this.showCountdownDialog = false,
    this.countdownSeconds = 10,
    this.currentChannelId,
  });

  @override
  List<Object?> get props => [
    reminder,
    action,
    showCountdownDialog,
    countdownSeconds,
    currentChannelId,
  ];
}
