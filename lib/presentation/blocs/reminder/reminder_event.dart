import 'package:equatable/equatable.dart';
import '../../../domain/entities/reminder.dart';

abstract class ReminderEvent extends Equatable {
  const ReminderEvent();

  @override
  List<Object?> get props => [];
}

/// Load all reminders
class LoadRemindersEvent extends ReminderEvent {
  const LoadRemindersEvent();
}

/// Add new reminder
class AddReminderEvent extends ReminderEvent {
  final Reminder reminder;

  const AddReminderEvent({required this.reminder});

  @override
  List<Object?> get props => [reminder];
}

/// Update existing reminder
class UpdateReminderEvent extends ReminderEvent {
  final Reminder reminder;

  const UpdateReminderEvent({required this.reminder});

  @override
  List<Object?> get props => [reminder];
}

/// Delete reminder by ID
class DeleteReminderEvent extends ReminderEvent {
  final String reminderId;

  const DeleteReminderEvent({required this.reminderId});

  @override
  List<Object?> get props => [reminderId];
}

/// Trigger reminder notification
class TriggerReminderEvent extends ReminderEvent {
  final Reminder reminder;
  final String? currentChannelId;

  const TriggerReminderEvent({required this.reminder, this.currentChannelId});

  @override
  List<Object?> get props => [reminder, currentChannelId];
}

/// Snooze reminder for X minutes
class SnoozeReminderEvent extends ReminderEvent {
  final String reminderId;
  final int minutes;

  const SnoozeReminderEvent({required this.reminderId, this.minutes = 5});

  @override
  List<Object?> get props => [reminderId, minutes];
}

/// Dismiss active reminder
class DismissReminderEvent extends ReminderEvent {
  final String reminderId;

  const DismissReminderEvent({required this.reminderId});

  @override
  List<Object?> get props => [reminderId];
}

/// Check for due reminders (background service)
class CheckDueRemindersEvent extends ReminderEvent {
  final String? currentChannelId;
  final bool isChannelSurfing;

  const CheckDueRemindersEvent({
    this.currentChannelId,
    this.isChannelSurfing = false,
  });

  @override
  List<Object?> get props => [currentChannelId, isChannelSurfing];
}

/// Toggle reminder enabled/disabled
class ToggleReminderEvent extends ReminderEvent {
  final String reminderId;
  final bool isEnabled;

  const ToggleReminderEvent({
    required this.reminderId,
    required this.isEnabled,
  });

  @override
  List<Object?> get props => [reminderId, isEnabled];
}

/// Update global reminder settings
class UpdateReminderSettingsEvent extends ReminderEvent {
  final bool globalEnabled;
  final int defaultReminderMinutes;
  final bool notificationSoundEnabled;

  const UpdateReminderSettingsEvent({
    required this.globalEnabled,
    required this.defaultReminderMinutes,
    required this.notificationSoundEnabled,
  });

  @override
  List<Object?> get props => [
    globalEnabled,
    defaultReminderMinutes,
    notificationSoundEnabled,
  ];
}
