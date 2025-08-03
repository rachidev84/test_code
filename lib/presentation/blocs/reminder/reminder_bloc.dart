import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/usecases/manage_reminders_usecase.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final ManageRemindersUseCase manageReminders;

  // Smart logic tracking
  DateTime? _lastChannelSwitch;
  bool _isChannelSurfing = false;
  // String? _currentChannelId;

  ReminderBloc({required this.manageReminders})
    : super(const ReminderInitial()) {
    on<LoadRemindersEvent>(_onLoadReminders);
    on<AddReminderEvent>(_onAddReminder);
    on<UpdateReminderEvent>(_onUpdateReminder);
    on<DeleteReminderEvent>(_onDeleteReminder);
    on<TriggerReminderEvent>(_onTriggerReminder);
    on<SnoozeReminderEvent>(_onSnoozeReminder);
    on<DismissReminderEvent>(_onDismissReminder);
    on<CheckDueRemindersEvent>(_onCheckDueReminders);
    on<ToggleReminderEvent>(_onToggleReminder);
    on<UpdateReminderSettingsEvent>(_onUpdateReminderSettings);
  }

  /// Load all reminders
  Future<void> _onLoadReminders(
    LoadRemindersEvent event,
    Emitter<ReminderState> emit,
  ) async {
    emit(const ReminderLoading());

    try {
      final reminders = await manageReminders.getReminders();
      emit(ReminderLoaded(reminders: reminders));
    } catch (e) {
      emit(ReminderError(message: e.toString()));
    }
  }

  /// Add new reminder
  Future<void> _onAddReminder(
    AddReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      try {
        final newReminder = await manageReminders.createReminder(
          event.reminder,
        );
        final updatedReminders = List<Reminder>.from(currentState.reminders)
          ..add(newReminder);

        emit(currentState.copyWith(reminders: updatedReminders));
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Update existing reminder
  Future<void> _onUpdateReminder(
    UpdateReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      try {
        await manageReminders.updateReminder(event.reminder);
        final updatedReminders = currentState.reminders.map((r) {
          return r.id == event.reminder.id ? event.reminder : r;
        }).toList();

        emit(currentState.copyWith(reminders: updatedReminders));
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Delete reminder by ID
  Future<void> _onDeleteReminder(
    DeleteReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      try {
        await manageReminders.deleteReminder(event.reminderId);
        final updatedReminders = currentState.reminders
            .where((r) => r.id != event.reminderId)
            .toList();

        emit(currentState.copyWith(reminders: updatedReminders));
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Trigger reminder notification with smart logic
  Future<void> _onTriggerReminder(
    TriggerReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      // Smart logic: Check if we should show countdown dialog
      final shouldShowCountdown = _shouldShowCountdownDialog(
        reminder: event.reminder,
        currentChannelId: event.currentChannelId,
      );

      if (shouldShowCountdown) {
        // Show countdown dialog
        emit(
          ReminderActionState(
            reminder: event.reminder,
            action: event.reminder.action,
            showCountdownDialog: true,
            countdownSeconds: 10,
            currentChannelId: event.currentChannelId,
          ),
        );
      } else {
        // Just show notification
        emit(currentState.copyWith(triggeredReminder: event.reminder));
      }
    }
  }

  /// Snooze reminder for X minutes
  Future<void> _onSnoozeReminder(
    SnoozeReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      try {
        final reminder = currentState.reminders.firstWhere(
          (r) => r.id == event.reminderId,
        );
        final snoozedReminder = reminder.copyWith(
          scheduledTime: reminder.scheduledTime.add(
            Duration(minutes: event.minutes),
          ),
        );

        await manageReminders.updateReminder(snoozedReminder);
        final updatedReminders = currentState.reminders.map((r) {
          return r.id == event.reminderId ? snoozedReminder : r;
        }).toList();

        emit(
          currentState.copyWith(
            reminders: updatedReminders,
            triggeredReminder: null, // Clear triggered reminder
          ),
        );
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Dismiss active reminder
  Future<void> _onDismissReminder(
    DismissReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      try {
        final reminder = currentState.reminders.firstWhere(
          (r) => r.id == event.reminderId,
        );
        final dismissedReminder = reminder.copyWith(isActive: false);

        await manageReminders.updateReminder(dismissedReminder);
        final updatedReminders = currentState.reminders.map((r) {
          return r.id == event.reminderId ? dismissedReminder : r;
        }).toList();

        emit(
          currentState.copyWith(
            reminders: updatedReminders,
            triggeredReminder: null, // Clear triggered reminder
          ),
        );
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Check for due reminders (background service)
  Future<void> _onCheckDueReminders(
    CheckDueRemindersEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      // Update channel surfing state
      _updateChannelSurfingState(event.isChannelSurfing);
      // _currentChannelId = event.currentChannelId;

      // Check for due reminders
      final dueReminders = currentState.dueReminders;

      for (final reminder in dueReminders) {
        // Smart logic: Only trigger if conditions are met
        if (_shouldTriggerReminder(reminder, event.currentChannelId)) {
          add(
            TriggerReminderEvent(
              reminder: reminder,
              currentChannelId: event.currentChannelId,
            ),
          );
          break; // Only trigger one reminder at a time
        }
      }
    }
  }

  /// Toggle reminder enabled/disabled
  Future<void> _onToggleReminder(
    ToggleReminderEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      try {
        final reminder = currentState.reminders.firstWhere(
          (r) => r.id == event.reminderId,
        );
        final toggledReminder = reminder.copyWith(isActive: event.isEnabled);

        await manageReminders.updateReminder(toggledReminder);
        final updatedReminders = currentState.reminders.map((r) {
          return r.id == event.reminderId ? toggledReminder : r;
        }).toList();

        emit(currentState.copyWith(reminders: updatedReminders));
      } catch (e) {
        emit(currentState.copyWith(hasError: true));
      }
    }
  }

  /// Update global reminder settings
  Future<void> _onUpdateReminderSettings(
    UpdateReminderSettingsEvent event,
    Emitter<ReminderState> emit,
  ) async {
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;

      emit(
        currentState.copyWith(
          globalEnabled: event.globalEnabled,
          defaultReminderMinutes: event.defaultReminderMinutes,
          notificationSoundEnabled: event.notificationSoundEnabled,
        ),
      );
    }
  }

  /// Smart logic: Determine if countdown dialog should be shown
  bool _shouldShowCountdownDialog({
    required Reminder reminder,
    String? currentChannelId,
  }) {
    // Don't show if reminder action is notification only
    if (reminder.action == ReminderAction.notificationOnly) {
      return false;
    }

    // Don't show if user is already on the reminder channel
    if (currentChannelId == reminder.channelId) {
      return false;
    }

    // Don't show if user is channel surfing
    if (_isChannelSurfing) {
      return false;
    }

    // Don't show if user just switched channels (within last 5 seconds)
    if (_lastChannelSwitch != null) {
      final timeSinceSwitch = DateTime.now()
          .difference(_lastChannelSwitch!)
          .inSeconds;
      if (timeSinceSwitch < 5) {
        return false;
      }
    }

    return true;
  }

  /// Smart logic: Determine if reminder should be triggered
  bool _shouldTriggerReminder(Reminder reminder, String? currentChannelId) {
    // Don't trigger if global reminders are disabled
    if (state is ReminderLoaded) {
      final currentState = state as ReminderLoaded;
      if (!currentState.globalEnabled) {
        return false;
      }
    }

    // Don't trigger if reminder is not active
    if (!reminder.isActive) {
      return false;
    }

    // Don't trigger if user is channel surfing
    if (_isChannelSurfing) {
      return false;
    }

    // Don't trigger if user just switched channels (within last 3 seconds)
    if (_lastChannelSwitch != null) {
      final timeSinceSwitch = DateTime.now()
          .difference(_lastChannelSwitch!)
          .inSeconds;
      if (timeSinceSwitch < 3) {
        return false;
      }
    }

    return true;
  }

  /// Update channel surfing state
  void _updateChannelSurfingState(bool isSurfing) {
    if (isSurfing) {
      _isChannelSurfing = true;
      _lastChannelSwitch = DateTime.now();
    } else {
      // Reset surfing state after 2 seconds of no surfing
      Future.delayed(const Duration(seconds: 2), () {
        _isChannelSurfing = false;
      });
    }
  }

  /// Public method to update current channel (called from player)
  void updateCurrentChannel(String? channelId) {
    // _currentChannelId = channelId;
    _lastChannelSwitch = DateTime.now();
  }

  /// Public method to set channel surfing state
  void setChannelSurfing(bool isSurfing) {
    _updateChannelSurfingState(isSurfing);
  }
}
